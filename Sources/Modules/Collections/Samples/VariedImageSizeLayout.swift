import WinUI
import WindowsFoundation

/// 上游 Layouts/VariedImageSizeLayout.cs：条目依次放进最矮的一列，各列宽度固定为 width，条目高度随内容不同。
/// 条目的边界按索引缓存；可用宽度变了或集合变了（OnItemsChangedCore）就整表重算。
final class VariedImageSizeLayout: VirtualizingLayout, @unchecked Sendable {
    nonisolated override init() { super.init() }

    var width: Float = 150
    private var firstIndex = 0
    private var lastIndex = 0
    private var lastAvailableWidth: Float = 0
    private var columnOffsets: [Float] = []
    private var cachedBounds: [Rect] = []
    private var cachedBoundsInvalid = false

    override func onItemsChangedCore(
        _ context: VirtualizingLayoutContext!, _ source: Any!, _ args: NotifyCollectionChangedEventArgs!
    ) throws {
        cachedBounds.removeAll()
        firstIndex = 0
        lastIndex = 0
        cachedBoundsInvalid = true
        try invalidateMeasure()
    }

    override func measureOverride(_ context: VirtualizingLayoutContext!, _ availableSize: Size) throws -> Size {
        let viewport = context.realizationRect
        if availableSize.width != lastAvailableWidth || cachedBoundsInvalid {
            updateCachedBounds(forWidth: availableSize.width)
            lastAvailableWidth = availableSize.width
        }
        if columnOffsets.isEmpty {
            columnOffsets = Array(repeating: 0, count: columnCount(forWidth: availableSize.width))
        }

        let itemCount = Int(context.itemCount)
        let viewportBottom = viewport.y + viewport.height
        firstIndex = startIndex(for: viewport)
        var index = firstIndex
        var nextOffset: Float = -1
        // 从起始索引量到视口底部
        while index < itemCount && nextOffset < viewportBottom {
            let child: UIElement = try context.getOrCreateElementAt(Int32(index))
            try child.measure(Size(width: width, height: availableSize.height))
            if index >= cachedBounds.count {
                let column = lowestColumn()
                nextOffset = columnOffsets[column]
                cachedBounds.append(Rect(x: Float(column) * width, y: nextOffset, width: width, height: child.desiredSize.height))
                columnOffsets[column] += child.desiredSize.height
            } else if index + 1 == cachedBounds.count {
                nextOffset = columnOffsets[lowestColumn()]
            } else {
                nextOffset = cachedBounds[index + 1].y
            }
            lastIndex = index
            index += 1
        }
        return Size(width: availableSize.width, height: columnOffsets.max() ?? 0)
    }

    override func arrangeOverride(_ context: VirtualizingLayoutContext!, _ finalSize: Size) throws -> Size {
        for index in firstIndex...lastIndex where index < cachedBounds.count {
            let child: UIElement = try context.getOrCreateElementAt(Int32(index))
            try child.arrange(cachedBounds[index])
        }
        return finalSize
    }

    private func updateCachedBounds(forWidth availableWidth: Float) {
        columnOffsets = Array(repeating: 0, count: columnCount(forWidth: availableWidth))
        for index in cachedBounds.indices {
            let column = lowestColumn()
            let height = cachedBounds[index].height
            cachedBounds[index] = Rect(x: Float(column) * width, y: columnOffsets[column], width: width, height: height)
            columnOffsets[column] += height
        }
        cachedBoundsInvalid = false
    }

    /// 宽度不定（不在 ScrollViewer 里）时按一列算，免得无穷大转整数崩溃。
    private func columnCount(forWidth availableWidth: Float) -> Int {
        availableWidth.isFinite ? max(1, Int(availableWidth / width)) : 1
    }

    /// 第一个与视口相交的索引。
    private func startIndex(for viewport: Rect) -> Int {
        let viewportBottom = viewport.y + viewport.height
        return cachedBounds.firstIndex { $0.y < viewportBottom && $0.y + $0.height > viewport.y } ?? 0
    }

    private func lowestColumn() -> Int {
        columnOffsets.indices.min { columnOffsets[$0] < columnOffsets[$1] } ?? 0
    }
}
