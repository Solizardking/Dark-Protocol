# Assumptions and coverage limits

Quoted or condensed from Aristotle's own summary (SUMMARY.verbatim.md). If any of these fails, the result says nothing about that case.

## Assumed

- **Aristotle:** Reset: rst_n is low up to and including the first rising edge of clk, and high at all times afterwards.
- **Aristotle:** Clock: unconstrained (free). Delays count rising edges of clk. The formal witness uses a regular toggling clock.
- **Aristotle:** Other inputs: no constraints.
- **Aristotle:** Power-on state: no assumption about register values before the reset edge.
- **Aristotle:** disable iff: the assertion is disabled only by rst_n low, exactly as written in the RTL. "I added no other assumptions."
- **scope:** Built from aristotle.f with DEMO_CAP_BUG defined (a deliberately planted bug used as a demonstration of bug-finding). Only R-2 was worked.

## Not verified

- Every other requirement in this variant (not requested).
