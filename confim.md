rather than a Flex,
like a ListView.
The specific RenderFlex in question is: RenderFlex#bd34c relayoutBoundary=up3
OVERFLOWING:
  creator: Column ← Padding ← DecoratedBox ← Container ← Stack ← Listener ←
  _GestureSemantics ←
    RawGestureDetector ← GestureDetector ← OperatorCard ← RepaintBoundary ←
    IndexedSemantics ← ⋯
  parentData: offset=Offset(14.0, 14.0) (can use size)
  constraints: BoxConstraints(0.0<=w<=79.6, 0.0<=h<=102.0)
  size: Size(72.5, 102.0)
  direction: vertical
  mainAxisAlignment: center
  mainAxisSize: max
  crossAxisAlignment: center
  verticalDirection: down
  spacing: 0.0
