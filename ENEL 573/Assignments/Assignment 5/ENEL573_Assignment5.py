"""
HW Assignment 5 - TCP congestion control
Problem 1: rebuild the congestion window plot round by round with TCP Reno rules
           and read off every answer (a to i).
Problem 3: AIMD without slow start, 1 MSS -> 6 MSS, average throughput up to 5 RTT.
"""

SSTHRESH_0 = 32                    # initial threshold (cwnd stops doubling at 32)
LOSSES = {16: "3dupACK", 22: "timeout"}   # loss events seen in the plot
ROUNDS = 26
SLOW, CA = "slow start", "cong. avoid."


def reno(rounds, ssthresh, losses):
    """Return a list of (round, cwnd, ssthresh, phase) for every transmission round."""
    rows, cwnd = [], 1
    for r in range(1, rounds + 1):
        phase = SLOW if cwnd < ssthresh else CA
        rows.append((r, cwnd, ssthresh, phase))
        if r in losses:                             # loss detected after round r
            ssthresh = cwnd // 2                    # threshold = half of cwnd
            cwnd = ssthresh if losses[r] == "3dupACK" else 1
        elif cwnd < ssthresh:
            cwnd = min(2 * cwnd, ssthresh)          # slow start: double every RTT
        else:
            cwnd += 1                               # congestion avoidance: +1 MSS per RTT
    return rows


def intervals(rows, phase):
    """Rounds [start, end] over which the window grows in the given phase.
    A step r -> r+1 belongs to the phase of round r unless a loss happens after r."""
    out = []
    for r, _, _, p in rows[:-1]:
        if p != phase or r in LOSSES:
            continue
        if out and out[-1][1] == r:
            out[-1][1] = r + 1                      # extend the current interval
        else:
            out.append([r, r + 1])
    return out


def round_of_segment(rows, n):
    """Transmission round in which segment number n is sent."""
    sent = 0
    for r, cwnd, _, _ in rows:
        if sent + cwnd >= n:
            return r, sent + 1, sent + cwnd
        sent += cwnd


def problem1():
    rows = reno(ROUNDS, SSTHRESH_0, LOSSES)
    print("Problem 1: TCP Reno window, round by round")
    print("%5s %6s %9s  %-13s %s" % ("round", "cwnd", "threshold", "phase", "segments sent"))
    sent = 0
    for r, cwnd, th, ph in rows:
        note = "  <- %s" % LOSSES[r] if r in LOSSES else ""
        print("%5d %6d %9d  %-13s %4d - %-4d%s" % (r, cwnd, th, ph, sent + 1, sent + cwnd, note))
        sent += cwnd

    th = {r: t for r, _, t, _ in rows}
    cw = {r: c for r, c, _, _ in rows}
    seg_round, first, last = round_of_segment(rows, 70)
    print()
    print("a) slow start rounds          :", intervals(rows, SLOW))
    print("b) congestion avoidance rounds:", intervals(rows, CA))
    print("c) after round 16: cwnd %d -> %d (halved), so triple duplicate ACK" % (cw[16], cw[17]))
    print("d) after round 22: cwnd %d -> %d (back to 1), so timeout" % (cw[22], cw[23]))
    print("e) initial threshold          :", th[1])
    print("f) threshold at round 18      :", th[18])
    print("g) threshold at round 24      :", th[24])
    print("h) segment 70 is sent in round %d (that round sends segments %d to %d)"
          % (seg_round, first, last))
    new_th = cw[26] // 2
    print("i) 3 dup ACKs after round 26  : threshold = %d/2 = %d, cwnd = %d + 3 = %d"
          % (cw[26], new_th, new_th, new_th + 3))


def problem3(start=1, target=6, t_end=5):
    print("\nProblem 3: AIMD, no slow start, no loss")
    cwnd, t, sent = start, 0, 0
    print("%8s %10s %18s" % ("time", "CongWin", "sent in this RTT"))
    while t < t_end:
        print("%5d RTT %6d MSS %14d MSS" % (t, cwnd, cwnd))
        sent += cwnd
        cwnd += 1                                   # +1 MSS per batch of ACKs (one RTT)
        t += 1
    print("a) CongWin goes from %d MSS to %d MSS in %d RTT" % (start, target, target - start))
    print("b) %d MSS sent in %d RTT -> average throughput = %d/%d = %g MSS/RTT"
          % (sent, t_end, sent, t_end, sent / t_end))


if __name__ == "__main__":
    problem1()
    problem3()
