#include <iostream>
#include <thread>
#include <atomic>
#include <sched.h>
#include <pthread.h>

#ifdef __APPLE__
#include <mach/thread_policy.h>
#include <mach/thread_act.h>
#endif

/**
 * @brief Pin the current thread to a specific CPU core.
 */
void pin_thread(int core_id) {
#ifdef __APPLE__
    // macOS affinity implementation
    thread_affinity_policy_data_t policy = { core_id };
    thread_port_t mach_thread = pthread_mach_thread_np(pthread_self());
    thread_policy_set(mach_thread, THREAD_AFFINITY_POLICY, (thread_policy_t)&policy, THREAD_AFFINITY_POLICY_COUNT);
    std::cout << "macOS: Thread suggested for affinity tag " << core_id << std::endl;
#else
    // Linux affinity implementation
    cpu_set_t cpuset;
    CPU_ZERO(&cpuset);
    CPU_SET(core_id, &cpuset);
    pthread_t current_thread = pthread_self();
    if (pthread_setaffinity_np(current_thread, sizeof(cpu_set_t), &cpuset) != 0) {
        std::cerr << "Error pinning thread to core " << core_id << std::endl;
    } else {
        std::cout << "Linux: Thread successfully pinned to core " << core_id << std::endl;
    }
#endif
}

/**
 * @brief Simplified Order Structure matching hardware
 */
struct Order {
    uint32_t symbol_id;
    uint32_t price;
    uint32_t quantity;
    bool side; // 0: Buy, 1: Sell
};

class AlphaEngine {
public:
    AlphaEngine() : running_(true) {}

    void run() {
        pin_thread(1); // Pin to core 1 for low jitter

        std::cout << "AetherTrade Alpha Engine started..." << std::endl;

        while (running_) {
            // 1. Poll for Market Data from FPGA (Simulated PCIe read)
            // In a real system, this would be a pointer to a DMA ring buffer
            poll_market_data();

            // 2. Execute Alpha Logic
            execute_logic();

            // 3. Send Signal to FPGA (Simulated PCIe write)
            // Only if a threshold is met
        }
    }

    void stop() {
        running_ = false;
    }

private:
    std::atomic<bool> running_;

    void poll_market_data() {
        // Busy-wait polling for new data
        // In reality, we'd check a memory-mapped tail pointer
    }

    void execute_logic() {
        // Example: Simple mean reversion or momentum logic
        // This must be O(1) and extremely fast
    }
};

int main() {
    AlphaEngine engine;
    
    // Run in a separate thread to keep main thread for control/UI
    std::thread engine_thread([&engine]() {
        engine.run();
    });

    std::cout << "Press Enter to stop the engine..." << std::endl;
    std::cin.get();

    engine.stop();
    engine_thread.join();

    return 0;
}
