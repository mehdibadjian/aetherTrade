#include <iostream>
#include "risk_check_core.cpp"

int main() {
    hls::stream<Order> in_order;
    hls::stream<RiskResult> out_result;

    // Test 1: Valid Order
    Order ord1 = {1, 1000, 500, 0}; // Buy 500 @ $10.00
    in_order.write(ord1);
    risk_check_core(in_order, out_result);
    RiskResult res1 = out_result.read();
    if (res1.approved) std::cout << "Test 1 Passed" << std::endl;
    else std::cout << "Test 1 Failed" << std::endl;

    // Test 2: Price Out of Bounds (Too High)
    Order ord2 = {1, 600000, 500, 0}; // Buy 500 @ $6000.00
    in_order.write(ord2);
    risk_check_core(in_order, out_result);
    RiskResult res2 = out_result.read();
    if (!res2.approved && res2.error_code == 2) std::cout << "Test 2 Passed" << std::endl;
    else std::cout << "Test 2 Failed" << std::endl;

    return 0;
}
