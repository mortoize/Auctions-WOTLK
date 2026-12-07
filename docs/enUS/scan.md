# Scanning and price freshness

A normal search pages through the matching auctions. Full scan records market summaries across the AH. The default remains paged scanning. Pause/resume preserves a resumable scan where available; Stop also cancels its pending aggregation and continuation. Neither action erases price history or an already submitted transaction.

The progress display separates receiving, reading and saving. Completion is reported after the data has been committed. A result can have complete aggregated totals but a bounded visible offer list. Missing links or sellers can require bounded rereading; timeout and incomplete data remain visible conditions rather than invented zero prices.

Market history is a saved observation with a source and timestamp. It is useful for comparison and approximate planning, but is not proof that the same auctions still exist. Shopping retains separate quotes for separate materials. A list event for one material does not refresh every cached price.

The experimental getAll path is a separate option and remains unsuitable as a default shortcut on unverified realms. The normal acceleration comes from reusing a valid current page, restoring compatible page context and avoiding unnecessary planner yields. Native server query throttling still applies.
