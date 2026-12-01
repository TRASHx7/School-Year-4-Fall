"""
Project 3 - Question 1: Protocol header analysis
Parses captured Ethernet frames (ARP and TCP) byte by byte, in the same format
as the example in section 2.3 of the manual, and colours each layer:
    red = layer 2 (Ethernet)   green = layer 3 (IP / ARP)
    blue = layer 4 (TCP/UDP)   yellow = application data

How to get the frames from Wireshark:
    1. Capture, then filter with  arp  (and then  tcp ).
    2. Right click a frame -> Copy -> ...as a Hex Stream.
    3. Paste it after "ARP:" or "TCP:" in frames.txt (next to this file).
"""
import os
import sys

RED, GREEN, BLUE, YELLOW, BOLD, RESET = (
    "\033[91m", "\033[92m", "\033[94m", "\033[93m", "\033[1m", "\033[0m")
LAYER = {2: RED, 3: GREEN, 4: BLUE, 7: YELLOW}
FRAMES_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "frames.txt")

ETHER_TYPES = {0x0800: "IPv4", 0x0806: "ARP", 0x86DD: "IPv6", 0x8100: "802.1Q VLAN"}
IP_PROTOCOLS = {1: "ICMP", 6: "TCP", 17: "UDP"}
PORTS = {20: "FTP data", 21: "FTP", 22: "SSH", 23: "Telnet", 25: "SMTP", 53: "DNS",
         80: "HTTP", 110: "POP3", 143: "IMAP", 443: "HTTPS (TLS)", 993: "IMAPS",
         3389: "RDP", 5228: "Google services (TLS)", 8080: "HTTP alternate"}
PRECEDENCE = ["Routine", "Priority", "Immediate", "Flash", "Flash Override",
              "CRITIC/ECP", "Internetwork Control", "Network Control"]
TLS_TYPES = {20: "Change Cipher Spec", 21: "Alert", 22: "Handshake", 23: "Application Data"}

if os.name == "nt":
    os.system("")                       # turns on ANSI colours in the Windows console


def hx(b):
    return " ".join("%02x" % x for x in b)


def u16(b):
    return int.from_bytes(b, "big")


def mac(b):
    return ":".join("%02x" % x for x in b)


def ip(b):
    return ".".join(str(x) for x in b)


def mac_kind(b):
    if b == b"\xff" * 6:
        return "broadcast"
    return "multicast" if b[0] & 1 else "unicast"


def bits(n, width=8):
    return " ".join(format(n, "0%db" % width))


def checksum(data):
    """Internet checksum (RFC 1071). Returns 0 when a header with its checksum is valid."""
    if len(data) % 2:
        data += b"\x00"
    s = sum(u16(data[i:i + 2]) for i in range(0, len(data), 2))
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return ~s & 0xFFFF


class Report:
    """Collects the colour of every byte and the comment lines for one frame."""
    def __init__(self, frame):
        self.frame, self.colour, self.lines = frame, [None] * len(frame), []

    def layer(self, start, end, n):
        for i in range(start, end):
            self.colour[i] = LAYER[n]

    def head(self, text, n):
        self.lines.append("\n%s%s%s%s" % (BOLD, LAYER[n], text, RESET))

    def field(self, raw, text, n):
        self.lines.append("%s%-17s%s %s" % (LAYER[n], hx(raw), RESET, text))

    def note(self, text):
        self.lines.append(" " * 18 + text)

    def dump(self):
        """Hex dump, 16 bytes per line, each byte in the colour of its layer."""
        print("%sColour-coded frame (%d bytes):%s" % (BOLD, len(self.frame), RESET))
        for off in range(0, len(self.frame), 16):
            row = "".join("%s%02x%s " % (self.colour[i] or "", self.frame[i], RESET)
                          for i in range(off, min(off + 16, len(self.frame))))
            print("  %04x  %s" % (off, row))
        print("  key: %sL2 Ethernet%s  %sL3 IP/ARP%s  %sL4 TCP/UDP%s  %sapplication data%s"
              % (RED, RESET, GREEN, RESET, BLUE, RESET, YELLOW, RESET))


def ethernet(f, r):
    r.layer(0, 14, 2)
    r.head("Ethernet header (layer 2):", 2)
    r.field(f[0:6], "Destination MAC address is %s (%s)." % (mac(f[0:6]), mac_kind(f[0:6])), 2)
    r.field(f[6:12], "Source MAC address is %s (%s)." % (mac(f[6:12]), mac_kind(f[6:12])), 2)
    t = u16(f[12:14])
    r.field(f[12:14], "The payload type is %s (0x%04x)." % (ETHER_TYPES.get(t, "unknown"), t), 2)
    return t


def padding(f, r, end):
    if end < len(f):
        r.layer(end, len(f), 2)
        r.head("Ethernet padding / trailer (layer 2):", 2)
        r.field(f[end:end + 4], "%d byte(s) of padding added so the frame reaches the "
                "60-byte minimum (64 with the 4-byte CRC, which Wireshark does not show)."
                % (len(f) - end), 2)


def arp(f, r):
    a = f[14:42]
    r.layer(14, 42, 3)
    op = u16(a[6:8])
    r.head("ARP packet (layer 3, RFC 826):", 3)
    r.field(a[0:2], "Hardware type = %d (Ethernet)." % u16(a[0:2]), 3)
    r.field(a[2:4], "Protocol type = 0x%04x (IPv4)." % u16(a[2:4]), 3)
    r.field(a[4:5], "Hardware address length = %d bytes (MAC)." % a[4], 3)
    r.field(a[5:6], "Protocol address length = %d bytes (IPv4)." % a[5], 3)
    r.field(a[6:8], "Opcode = %d (%s)." % (op, {1: "request", 2: "reply"}.get(op, "?")), 3)
    r.field(a[8:14], "Sender MAC address is %s." % mac(a[8:14]), 3)
    r.field(a[14:18], "Sender IP address is %s." % ip(a[14:18]), 3)
    r.field(a[18:24], "Target MAC address is %s%s." % (
        mac(a[18:24]), " (unknown yet, this is what is being asked)" if op == 1 else ""), 3)
    r.field(a[24:28], "Target IP address is %s." % ip(a[24:28]), 3)
    if op == 1:
        r.note("Comment: %s asks 'who has %s? tell %s'. The highest layer protocol is ARP."
               % (ip(a[14:18]), ip(a[24:28]), ip(a[14:18])))
    else:
        r.note("Comment: %s answers '%s is at %s'. The highest layer protocol is ARP."
               % (ip(a[14:18]), ip(a[14:18]), mac(a[8:14])))
    padding(f, r, 42)
    return "ARP"


def ipv4(f, r):
    s = 14
    ihl = (f[s] & 0x0F) * 4
    total = u16(f[s + 2:s + 4])
    h = f[s:s + ihl]
    r.layer(s, s + ihl, 3)
    r.head("IP header (layer 3, RFC 791):", 3)
    r.field(h[0:1], "This is an IP version %d datagram." % (h[0] >> 4), 3)
    r.field(h[0:1], "The header length is %d x 4 = %d bytes%s." % (
        h[0] & 0x0F, ihl, "" if ihl == 20 else " (includes %d bytes of options)" % (ihl - 20)), 3)
    tos = h[1]
    r.field(h[1:2], "(%s in binary) Type of service:" % bits(tos), 3)
    r.note("%s  precedence = %s" % (format(tos >> 5, "03b"), PRECEDENCE[tos >> 5]))
    r.note("%d  %s delay" % ((tos >> 4) & 1, "Low" if (tos >> 4) & 1 else "Normal"))
    r.note("%d  %s throughput" % ((tos >> 3) & 1, "High" if (tos >> 3) & 1 else "Normal"))
    r.note("%d  %s reliability" % ((tos >> 2) & 1, "High" if (tos >> 2) & 1 else "Normal"))
    r.note("%s  last two bits (reserved)" % format(tos & 3, "02b"))
    r.field(h[2:4], "Total length of the IP datagram is %d (0x%04x) bytes." % (total, total), 3)
    r.field(h[4:6], "The identification of this datagram is 0x%04x (%d)." % (
        u16(h[4:6]), u16(h[4:6])), 3)
    fl = u16(h[6:8])
    df, mf, off = (fl >> 14) & 1, (fl >> 13) & 1, fl & 0x1FFF
    r.field(h[6:8], "(%s) Flags and fragment offset:" % bits(fl, 16), 3)
    r.note("%d  Don't Fragment flag %s" % (df, "set" if df else "unset"))
    r.note("%d  More Fragments flag %s" % (mf, "set" if mf else "unset"))
    r.note("Fragment offset is %d%s." % (off, ", so this is the only fragment of the datagram"
                                          if off == 0 and mf == 0 else ""))
    r.field(h[8:9], "Time to live = %d (0x%02x) more hops at most." % (h[8], h[8]), 3)
    proto = h[9]
    r.field(h[9:10], "The protocol on top is %s (0x%02x)." % (IP_PROTOCOLS.get(proto, "?"), proto), 3)
    ok = checksum(h) == 0
    r.field(h[10:12], "Header checksum 0x%04x (%s)." % (
        u16(h[10:12]), "verified correct" if ok else "does not verify; normal for frames sent by this PC (checksum offload)"), 3)
    r.field(h[12:16], "Source IP address is %s." % ip(h[12:16]), 3)
    r.field(h[16:20], "Destination IP address is %s." % ip(h[16:20]), 3)
    if ihl > 20:
        r.field(h[20:24], "IP options (%d bytes)." % (ihl - 20), 3)
    end = s + total
    body = s + ihl
    top = {6: tcp, 17: udp, 1: icmp}.get(proto)
    name = top(f, r, body, end, h) if top else IP_PROTOCOLS.get(proto, "IP")
    padding(f, r, end)
    return name


def pseudo(h, proto, seg):
    return h[12:20] + bytes([0, proto]) + len(seg).to_bytes(2, "big") + seg


def tcp(f, r, s, end, iph):
    t = f[s:end]
    off = (t[12] >> 4) * 4
    sp, dp = u16(t[0:2]), u16(t[2:4])
    r.layer(s, s + off, 4)
    r.head("TCP header (layer 4, RFC 793):", 4)
    r.field(t[0:2], "The source port is %d%s." % (sp, port_note(sp)), 4)
    r.field(t[2:4], "The destination port is %d%s." % (dp, port_note(dp)), 4)
    r.field(t[4:8], "The sequence number is %d." % int.from_bytes(t[4:8], "big"), 4)
    r.field(t[8:12], "The acknowledgement number is %d." % int.from_bytes(t[8:12], "big"), 4)
    r.field(t[12:13], "Data offset is %d (%d x 4) bytes. This is the length of the TCP header."
            % (off, off // 4), 4)
    fl = t[13]
    names = ["FIN", "SYN", "RST", "PSH", "ACK", "URG", "ECE", "CWR"]
    on = [n for i, n in enumerate(names) if fl >> i & 1]
    r.field(t[13:14], "(%s) Flags:" % bits(fl), 4)
    r.note("CWR %d  ECE %d  URG %d  ACK %d  PSH %d  RST %d  SYN %d  FIN %d" % tuple(
        fl >> i & 1 for i in range(7, -1, -1)))
    meaning = {"ACK": "the acknowledgement number field is valid",
               "PSH": "the receiver should push the data to the application at once",
               "SYN": "synchronise sequence numbers (connection set-up)",
               "FIN": "the sender has no more data (connection tear-down)",
               "RST": "reset the connection", "URG": "the urgent pointer is valid",
               "ECE": "ECN echo", "CWR": "congestion window reduced"}
    for n in on:
        r.note("%s is set: %s." % (n, meaning[n]))
    win = u16(t[14:16])
    r.field(t[14:16], "The receiver window size is %d (0x%04x) bytes "
            "(times the scale factor agreed in the SYN, if any)." % (win, win), 4)
    ok = checksum(pseudo(iph, 6, t)) == 0
    r.field(t[16:18], "Checksum of the whole TCP segment (%s)." % (
        "verified correct" if ok else "does not verify; normal for frames sent by this PC (checksum offload)"), 4)
    r.field(t[18:20], "Urgent pointer = %d (%s)." % (
        u16(t[18:20]), "used" if fl & 0x20 else "not used in this segment"), 4)
    if off > 20:
        r.field(t[20:24], "TCP options: %d bytes (not analysed)." % (off - 20), 4)
    return payload(f, r, s + off, end, "TCP", sp, dp)


def udp(f, r, s, end, iph):
    u = f[s:end]
    sp, dp = u16(u[0:2]), u16(u[2:4])
    r.layer(s, s + 8, 4)
    r.head("UDP header (layer 4, RFC 768):", 4)
    r.field(u[0:2], "The source port is %d%s." % (sp, port_note(sp)), 4)
    r.field(u[2:4], "The destination port is %d%s." % (dp, port_note(dp)), 4)
    r.field(u[4:6], "Length of the UDP datagram is %d bytes." % u16(u[4:6]), 4)
    r.field(u[6:8], "Checksum 0x%04x." % u16(u[6:8]), 4)
    return payload(f, r, s + 8, end, "UDP", sp, dp)


def icmp(f, r, s, end, iph):
    c = f[s:end]
    r.layer(s, s + 8, 4)
    kinds = {0: "echo reply", 3: "destination unreachable", 8: "echo request", 11: "time exceeded"}
    r.head("ICMP message (RFC 792):", 4)
    r.field(c[0:1], "Type = %d (%s)." % (c[0], kinds.get(c[0], "other")), 4)
    r.field(c[1:2], "Code = %d." % c[1], 4)
    r.field(c[2:4], "Checksum 0x%04x." % u16(c[2:4]), 4)
    r.field(c[4:8], "Identifier %d, sequence number %d." % (u16(c[4:6]), u16(c[6:8])), 4)
    if end > s + 8:
        r.layer(s + 8, end, 7)
    return "ICMP"


def port_note(p):
    if p in PORTS:
        return ", the well-known port for %s" % PORTS[p]
    if p >= 49152:
        return ", an ephemeral port chosen by the operating system"
    return ""


def payload(f, r, s, end, l4, sp, dp):
    """Highlight the application data and decide the highest layer protocol."""
    app = next((PORTS[p] for p in (sp, dp) if p in PORTS), None)
    if s >= end:
        r.head("Data: none", 7)
        r.note("Comment: this frame carries a pure %s %s with no application data." % (
            l4, "ACK" if l4 == "TCP" else "datagram"))
        r.note("The highest layer protocol is %s%s." % (
            l4, " (the connection belongs to %s)" % app if app else ""))
        return l4
    d = f[s:end]
    r.layer(s, end, 7)
    r.head("Application data (%d bytes):" % len(d), 7)
    r.field(d[:4], "... first bytes of the data, not analysed.", 7)
    if d[0] in TLS_TYPES and d[1] == 3 and len(d) >= 5:
        name = "TLS (%s)" % TLS_TYPES[d[0]]
        r.note("The data starts with a TLS record header: content type %d = %s, "
               "version 0x%04x, record length %d." % (d[0], TLS_TYPES[d[0]], u16(d[1:3]), u16(d[3:5])))
    else:
        name = app or "unknown application"
    r.note("The highest layer protocol is %s." % name)
    return name


def analyse(label, hexstream):
    f = bytes.fromhex("".join(hexstream.split()).replace(":", ""))
    r = Report(f)
    t = ethernet(f, r)
    top = {0x0806: arp, 0x0800: ipv4}.get(t)
    highest = top(f, r) if top else ETHER_TYPES.get(t, "unknown")
    print("\n%s%s %s frame %s%s" % (BOLD, "=" * 20, label, "=" * 20, RESET))
    r.dump()
    print("\n".join(r.lines))
    print("\n%sHighest layer protocol: %s%s" % (BOLD, highest, RESET))


def load(path):
    frames = []
    with open(path) as fh:
        for line in fh:
            if ":" in line and not line.lstrip().startswith("#"):
                label, data = line.split(":", 1)
                if data.strip():
                    frames.append((label.strip(), data.strip()))
    return frames


def main():
    """python ENEL573_Project3_Q1.py [frames file] [ARP|TCP ...]  (no label = every frame)"""
    args = sys.argv[1:]
    path = args.pop(0) if args and os.path.isfile(args[0]) else FRAMES_FILE
    wanted = {a.upper() for a in args}
    for label, data in load(path):
        if not wanted or label.upper() in wanted:
            analyse(label, data)


if __name__ == "__main__":
    main()
