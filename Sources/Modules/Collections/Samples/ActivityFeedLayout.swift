import WinUI
import WindowsFoundation

/// 上游 Layouts/ActivityFeedLayout.cs：每行三项，偶数行“窄、窄、宽”，奇数行“宽、窄、窄”。
/// 布局状态上游存在 context.layoutState 里，这里直接放在布局对象上——一个实例只服务一个 ItemsRepeater。
final class ActivityFeedLayout: VirtualizingLayout, @unchecked Sendable {
    nonisolated override init() { super.init() }

    var columnSpacing: Float = 0
    var rowSpacing: Float = 0
    /// nil（上游的 Size.Empty）时以第一个元素量出来的尺寸为准。
    var minItemSize: Size?

    /// 第一个已实现元素的索引，ArrangeOverride 以它为起点依次对应 layoutRects。
    private var firstRealizedIndex = 0
    private var layoutRects: [Rect] = []

    override func measureOverride(_ context: VirtualizingLayoutContext!, _ availableSize: Size) throws -> Size {
        if minItemSize == nil {
            let firstElement: UIElement = try context.getOrCreateElementAt(0)
            try firstElement.measure(Size(width: .infinity, height: .infinity))
            minItemSize = firstElement.desiredSize
        }
        let itemSize = minItemSize!
        let rowHeight = itemSize.height + rowSpacing
        let realization = context.realizationRect
        let firstRowIndex = max(Int(realization.y / rowHeight) - 1, 0)
        let lastRowIndex = min(Int((realization.y + realization.height) / rowHeight) + 1, Int(context.itemCount) / 3)

        layoutRects.removeAll(keepingCapacity: true)
        firstRealizedIndex = firstRowIndex * 3
        // 理想宽度：四件并排正好填满可用宽度，但不小于 MinItemSize.Width
        let itemWidth = max(itemSize.width, (availableSize.width - columnSpacing * 3) / 4)
        for row in firstRowIndex..<lastRowIndex {
            let boundsForRow = layoutBounds(forRow: row, itemWidth: itemWidth)
            for column in 0..<3 {
                let container: UIElement = try context.getOrCreateElementAt(Int32(row * 3 + column))
                try container.measure(Size(width: boundsForRow[column].width, height: boundsForRow[column].height))
                layoutRects.append(boundsForRow[column])
            }
        }
        let extentHeight = Float(Int(context.itemCount) / 3 - 1) * rowHeight + itemSize.height
        return Size(width: itemWidth * 4 + columnSpacing * 2, height: extentHeight)
    }

    override func arrangeOverride(_ context: VirtualizingLayoutContext!, _ finalSize: Size) throws -> Size {
        for (offset, rect) in layoutRects.enumerated() {
            let container: UIElement = try context.getOrCreateElementAt(Int32(firstRealizedIndex + offset))
            try container.arrange(rect)
        }
        return finalSize
    }

    private func layoutBounds(forRow row: Int, itemWidth: Float) -> [Rect] {
        let height = minItemSize!.height
        let wide = itemWidth * 2 + columnSpacing
        let widths = row.isMultiple(of: 2) ? [itemWidth, itemWidth, wide] : [wide, itemWidth, itemWidth]
        var bounds: [Rect] = []
        var x: Float = 0
        for width in widths {
            bounds.append(Rect(x: x, y: Float(row) * (height + rowSpacing), width: width, height: height))
            x += width + columnSpacing
        }
        return bounds
    }
}
