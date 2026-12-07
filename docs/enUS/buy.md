# Buying and shopping lists

Select an offer and use Buyout or Bid. Review the whole-stack quantity and total price: the native AH sells a complete auction stack. Every purchase needs a real click. Bid-only intent checks the current bid and minimum bid; a buyout can remain valid after a bid changes if its buyout price, seller, item variant and stack size still match.

The current native page is checked first. Several planned stacks on that page can be prepared without another query after the previous purchase is removed. If an offer moved, a compatible original query and page are tried before neighboring pages and complete fallback. An expired prepared offer is checked again.

AUCTION_ITEM_LIST_UPDATE reports a change to the current page. It does not confirm a purchase and does not update every material's market price. The separate server acknowledgment advances the purchase queue. An identical purchased row still visible in the list cannot be bought again until removal or a fresh query response.

On Lists, choose or create a list, set target quantities and price caps, then scan prices. Choose the allowed purchase budget before starting procurement. The planner chooses whole stacks within quantity, overbuy, price and budget limits. Purchased quantities awaiting mail count toward outstanding demand. If stock, a craft target or the offer changes, the queue can skip an unnecessary stack or stop with an explanation.
