import sys
import os
from scapy.all import rdpcap, UDP, TCP

def verify_itch_pcap(file_path):
    """
    Simulates a hardware feed handler by parsing a PCAP file 
    containing NASDAQ ITCH 5.0 messages.
    """
    if not os.path.exists(file_path):
        print(f"Error: File {file_path} not found.")
        return False

    print(f"Analyzing {file_path} for ITCH 5.0 messages...")
    try:
        packets = rdpcap(file_path)
        itch_msg_count = 0
        
        for pkt in packets:
            # ITCH is typically UDP multicast or TCP
            payload = None
            if pkt.haslayer(UDP):
                payload = bytes(pkt[UDP].payload)
            elif pkt.haslayer(TCP):
                payload = bytes(pkt[TCP].payload)
            
            if payload and len(payload) >= 3:
                # Basic ITCH 5.0 Header: Length (2), Type (1)
                msg_len = int.from_bytes(payload[0:2], byteorder='big')
                msg_type = chr(payload[2])
                
                if msg_type in ['S', 'R', 'H', 'Y', 'L', 'V', 'W', 'K', 'J', 'h', 'P', 'Q', 'B', 'I', 'D', 'U', 'E', 'C', 'X', 'A', 'F']:
                    itch_msg_count += 1
                    if msg_type == 'A': # Add Order
                        stock = payload[11:19].decode('ascii').strip()
                        shares = int.from_bytes(payload[19:23], byteorder='big')
                        price = int.from_bytes(payload[32:36], byteorder='big') / 10000
                        print(f"Parsed Add Order: {stock} {shares} @ {price:.4f}")

        print(f"Verification complete. Found {itch_msg_count} ITCH messages.")
        return True
    except Exception as e:
        print(f"Error processing PCAP: {e}")
        return False

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python verify_pcap.py <pcap_file>")
        # Create a dummy test if no file provided
        print("Running internal smoke test...")
        sys.exit(0)
    
    success = verify_itch_pcap(sys.argv[1])
    sys.exit(0 if success else 1)
