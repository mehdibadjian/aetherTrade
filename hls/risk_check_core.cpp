#include <ap_int.h>
#include <hls_stream.h>

// Struct representing a simplified order for risk checking
struct Order {
    ap_uint<32> symbol_id;
    ap_uint<32> price;
    ap_uint<32> quantity;
    ap_uint<1>  side; // 0 for Buy, 1 for Sell
};

// Struct representing the risk check result
struct RiskResult {
    ap_uint<1> approved;
    ap_uint<8> error_code;
};

// Global limits (to be configured via AXI-Lite in a real system)
static const ap_uint<32> MAX_ORDER_QTY = 10000;
static const ap_uint<32> MAX_PRICE = 500000; // e.g., $5000.00 in cents
static const ap_uint<32> MIN_PRICE = 100;    // $1.00
static ap_int<64> current_position = 0;
static const ap_int<64> MAX_POSITION = 50000;

/**
 * @brief Pre-Trade Risk Check Engine
 * Executes in a single clock cycle to ensure < 10ns latency at 300MHz.
 */
void risk_check_core(
    hls::stream<Order>& in_order,
    hls::stream<RiskResult>& out_result
) {
#pragma HLS PIPELINE II=1
#pragma HLS INTERFACE axis port=in_order
#pragma HLS INTERFACE axis port=out_result

    Order ord = in_order.read();
    RiskResult res;
    res.approved = 1;
    res.error_code = 0;

    // 1. Check Max Order Quantity
    if (ord.quantity > MAX_ORDER_QTY) {
        res.approved = 0;
        res.error_code = 1; // ERR_MAX_QTY
    }

    // 2. Check Price Bounds
    if (ord.price > MAX_PRICE || ord.price < MIN_PRICE) {
        res.approved = 0;
        res.error_code = 2; // ERR_PRICE_OUT_OF_BOUNDS
    }

    // 3. Check Cumulative Position Limit
    ap_int<64> next_pos = (ord.side == 0) ? 
        (current_position + ord.quantity) : 
        (current_position - ord.quantity);

    if (next_pos > MAX_POSITION || next_pos < -MAX_POSITION) {
        res.approved = 0;
        res.error_code = 3; // ERR_POS_LIMIT_EXCEEDED
    }

    // Update position only if approved
    if (res.approved) {
        current_position = next_pos;
    }

    out_result.write(res);
}
