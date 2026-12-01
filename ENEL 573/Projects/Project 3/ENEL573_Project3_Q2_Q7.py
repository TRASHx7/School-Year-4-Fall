"""
Project 3 - Questions 2 to 7: Network utilities
Runs arp, ipconfig, netstat, nslookup, ping and tracert, prints every output and
a short summary (ping average RTT, tracert hop count). Everything is also saved
to utilities_output.txt next to this file.

Run all questions:     python ENEL573_Project3_Q2_Q7.py
Run some questions:    python ENEL573_Project3_Q2_Q7.py 6 7
"""
import os
import re
import subprocess
import sys

WINDOWS = os.name == "nt"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT_FILE = os.path.join(HERE, "utilities_output.txt")

NSLOOKUP_HOSTS = ["www.mit.edu", "www.gmail.com", "www.facebook.com"]
PING_HOSTS = ["www.lemonde.fr", "www.ucla.edu"]
TRACE_HOSTS = ["www.youtube.com", "www.nytimes.com"]

if WINDOWS:
    PING, TRACE, IFCONFIG = ["ping", "-n", "4"], ["tracert", "-h", "30"], ["ipconfig"]
    # On Windows -i shows how long each connection has been in its state; -e gives interface counters
    NETSTAT_IN = [["netstat", "-in"], ["netstat", "-e"]]
else:
    PING, TRACE, IFCONFIG = ["ping", "-c", "4"], ["traceroute", "-m", "30"], ["ifconfig"]
    NETSTAT_IN = [["netstat", "-in"]]

QUESTIONS = {
    2: ("arp", [["arp", "-a"]]),
    3: ("ipconfig", [IFCONFIG]),
    4: ("netstat", NETSTAT_IN + [["netstat", "-s"], ["netstat", "-r"]]),
    5: ("nslookup", [["nslookup", h] for h in NSLOOKUP_HOSTS]),
    6: ("ping", [PING + [h] for h in PING_HOSTS]),
    7: ("tracert", [TRACE + [h] for h in TRACE_HOSTS]),
}


def run(cmd):
    """Run one command and return its output (stdout and stderr)."""
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=300)
        return (p.stdout + p.stderr).rstrip()
    except FileNotFoundError:
        return "(command not found on this machine)"
    except subprocess.TimeoutExpired:
        return "(timed out after 300 s)"


def ping_summary(text):
    """Packets lost and average RTT from Windows or Linux/macOS ping output."""
    lost = re.search(r"\((\d+)% loss\)|(\d+(?:\.\d+)?)% packet loss", text)
    avg = re.search(r"Average = (\d+)ms|= [\d.]+/([\d.]+)/", text)
    loss = next((g for g in lost.groups() if g), "?") if lost else "?"
    rtt = next((g for g in avg.groups() if g), None) if avg else None
    return "loss %s%%, average RTT = %s" % (loss, rtt + " ms" if rtt else "no reply")


def trace_summary(text):
    """Number of hops = number of the last hop line; '*' lines are hops that did not answer."""
    hops = [l for l in text.splitlines() if re.match(r"\s*\d+\s", l)]
    silent = [l for l in hops if re.fullmatch(r"\s*\d+(\s+\*)+\s*(Request timed out\.)?\s*", l)]
    if not hops:
        return "no hops"
    return "%s hops (%d did not reply)" % (hops[-1].split()[0], len(silent))


def main():
    wanted = [int(a) for a in sys.argv[1:]] or list(QUESTIONS)
    log, summary = [], []
    for q in wanted:
        name, cmds = QUESTIONS[q]
        for cmd in cmds:
            title = "Question %d (%s):  %s" % (q, name, " ".join(cmd))
            print("\n" + "=" * len(title) + "\n" + title + "\n" + "=" * len(title), flush=True)
            out = run(cmd)
            print(out, flush=True)
            log.append("%s\n%s\n" % (title, out))
            if q == 6:
                summary.append("ping %-18s %s" % (cmd[-1], ping_summary(out)))
            if q == 7:
                summary.append("tracert %-15s %s" % (cmd[-1], trace_summary(out)))
    if summary:
        print("\nSummary")
        print("\n".join(summary))
        log.append("Summary\n" + "\n".join(summary))
    with open(OUT_FILE, "w", encoding="utf-8") as fh:
        fh.write("\n".join(log))
    print("\nSaved to", OUT_FILE)


if __name__ == "__main__":
    main()
