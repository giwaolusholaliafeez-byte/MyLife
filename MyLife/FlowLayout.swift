//
//  FlowLayout.swift
//  MyLife
//

import SwiftUI

/// A custom layout that arranges items in a flowing horizontal pattern, wrapping to new lines when needed
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var alignment: HorizontalAlignment = .leading
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        return computeSize(rows: rows)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        placeRows(rows, in: bounds)
    }
    
    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubviews.Element]] {
        var rows: [[LayoutSubviews.Element]] = [[]]
        var currentRow = 0
        var remainingWidth = proposal.width ?? 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if rows[currentRow].isEmpty || remainingWidth >= size.width {
                rows[currentRow].append(subview)
                remainingWidth -= size.width + spacing
            } else {
                rows.append([subview])
                currentRow += 1
                remainingWidth = (proposal.width ?? 0) - size.width - spacing
            }
        }
        
        return rows
    }
    
    private func computeSize(rows: [[LayoutSubviews.Element]]) -> CGSize {
        var height: CGFloat = 0
        var maxWidth: CGFloat = 0
        
        for row in rows {
            var rowHeight: CGFloat = 0
            var rowWidth: CGFloat = 0
            
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                rowHeight = max(rowHeight, size.height)
                rowWidth += size.width + spacing
            }
            
            height += rowHeight + spacing
            maxWidth = max(maxWidth, rowWidth)
        }
        
        return CGSize(width: maxWidth, height: height - spacing)
    }
    
    private func placeRows(_ rows: [[LayoutSubviews.Element]], in bounds: CGRect) {
        var y = bounds.minY
        
        for row in rows {
            var x = bounds.minX
            var rowHeight: CGFloat = 0
            
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
            
            y += rowHeight + spacing
        }
    }
}

// MARK: - Preview
struct FlowLayout_Previews: PreviewProvider {
    static var previews: some View {
        FlowLayout(spacing: 8) {
            ForEach(["Cramps", "Headache", "Fatigue", "Bloating", "Nausea", "Backache"], id: \.self) { item in
                Text(item)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.pink.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
