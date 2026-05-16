#include <iostream>
#include <thread>
#include <atomic>
#include <sched.h>
#include <pthread.h>
#include <zmq.hpp> // ZeroMQ header

#ifdef __APPLE__
#include <mach/thread_policy.h>
#include <mach/thread_act.h>
#endif

/**
 * @brief Pin the current thread to a specific CPU core.
 */
void pin_thread(int core_id) {
#ifdef __APPLE__
    thread_affinity_policy_data_t policy = { core_id };
    thread_port_t mach_thread = pthread_mach_thread_np(pthread_self());
    thread_policy_set(mach_thread, THREAD_AFFINITY_POLICY, (thread_policy_t)&policy, THREAD_AFFINITY_POLICY_COUNT);
#else
    cpu_set_t cpuset;
    CPU_ZERO(&cpuset);
    CPU_SET(core_id, &cpuset);
    pthread_t current_thread = pthread_self();
    pthread_setaffinity_np(current_thread, sizeof(cpu_set_t), &cpuset);
#endif
}

class AlphaEngine {
public:
    AlphaEngine() : running_(true), context(1), publisher(context, ZMQ_PUB) {
        publisher.bind("tcp://*:5555");
    }

    void run() {
        pin_thread(1);
        std::cout << "AetherTrade Alpha Engine started on Core 1..." << std::endl;

        while (running_) {
            execute_logic();
            std::this_thread::sleep_for(std::chrono::milliseconds(100)); // Simulate work
        }
    }

    void stop() {
        running_ = false;
    }

private:
    std::atomic<bool> running_;
    zmq::context_t context;
    zmq::socket_t publisher;

    void execute_logic() {
        // Broadcast PnL and Signals via ZeroMQ
        std::string update = "PnL: 1250.45 | Signal: BUY";
        zmq::message_t message(update.size());
        memcpy(message.data(), update.data(), update.size());
        publisher.send(message, zmq::send_flags::none);
    }
};

int main() {
    AlphaEngine engine;
    std::thread engine_thread([&engine]() {
        engine.run();
    });

    std::cout << "Press Enter to stop the engine..." << std::endl;
    std::cin.get();

    engine.stop();
    engine_thread.join();

    return 0;
}
