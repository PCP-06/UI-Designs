import SwiftUI


struct ContentView: View {
    // snap positions for drawer
    let snaps: [CGFloat] = [200, 0]
    
    // current drag position
    @State private var position: CGSize = CGSize.zero
    
    // last confirmed position
    @State private var last: CGSize = CGSize.zero
    
    // navigation path for drawer
    @State private var path: [String] = []
    
    // color scheme environment
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        // layer background behind drawer
        ZStack {
            // background content
            backgroundContent
            
            // foreground drawer
            drawerContent
        }
    }
    
    // background color based on scheme
    private var backgroundColor: Color {
        // check color scheme
        let isDark: Bool = colorScheme == .dark
        
        // return appropriate color
        let color: Color = isDark ? Color(red: 0.05, green: 0.05, blue: 0.05) : Color(red: 0.92, green: 0.92, blue: 0.92)
        
        return color
    }
    
    // drawer color based on scheme
    private var drawerColor: Color {
        // check color scheme
        let isDark: Bool = colorScheme == .dark
        
        // return appropriate color
        let color: Color = isDark ? Color(red: 0.12, green: 0.12, blue: 0.12) : Color.white
        
        return color
    }
    
    // background content view
    private var backgroundContent: some View {
        // background container
        ZStack {
            // background color
            backgroundColor
                .ignoresSafeArea()
            
            // vertical stack for content
            VStack {
                // top section with toggle button
                topSection
                
                // spacer to push buttons down
                Spacer()
                
                // bottom buttons section
                bottomSection
            }
        }
    }
    
    // top section view
    private var topSection: some View {
        VStack {
            // top container
            HStack {
                // title label
                Text("Permanent Display")
                    .font(.title2)
                    .fontWeight(.bold)
                
                // spacer to push button
                Spacer()
                
                // toggle drawer button
                Button("Options") {
                    // toggle drawer position
                    toggleDrawer()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            Text("Hidden Display")
                .padding(.top, 100)
                .font(.title3)
        }
    }
    
    // bottom section view
    private var bottomSection: some View {
        // button stack
        VStack(spacing: 12) {
            // first button
            Button("Action One") {}
            
            // second button
            Button("Action Two") {}
            
            // third button
            Button("Action Three") {}
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    // drawer content view
    private var drawerContent: some View {
        // drawer container
        VStack(spacing: 0) {
            // drag handle area
            dragHandle
            
            // navigation content
            navigationContent
        }
        // drawer background
        .background {
            // rounded rectangle shape
            UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40)
                .fill(drawerColor)
                .shadow(color: Color.black.opacity(0.25), radius: 5, y: 0)
        }
        // set height based on position
        .containerRelativeFrame(.vertical) { length, axis in
            // calculate drawer height
            let height: CGFloat = length * 0.84 - position.height
            return height
        }
        // align to bottom
        .frame(maxHeight: .infinity, alignment: .bottom)
        // attach drag gesture
        .gesture(dragGesture)
    }
    
    // drag handle view
    private var dragHandle: some View {
        // handle container
        VStack(spacing: 12) {
            // visual handle bar
            Capsule()
                .fill(Color.gray.opacity(0.4))
                .frame(width: 36, height: 5)
                .padding(.top, 10)
            
            // header row
            HStack {
                // back button
                backButton
                
                // spacer
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
    }
    
    // back button view
    @ViewBuilder
    private var backButton: some View {
        // check if path has items
        let hasPath: Bool = !path.isEmpty
        
        // show button if navigated
        if hasPath {
            // back button
            Button("Back") {
                // remove last path item
                removeLastPathItem()
            }
        }
    }
    
    // navigation content view
    private var navigationContent: some View {
        // navigation stack
        NavigationStack(path: $path) {
            // root content
            scrollContent
                // navigation destination
                .navigationDestination(for: String.self) { destination in
                    // destination content
                    destinationContent(for: destination)
                }
        }
    }
    
    // scroll content view
    private var scrollContent: some View {
        // scrollable list
        ScrollView {
            // vertical stack of cells
            VStack(spacing: 10) {
                // iterate cells
                ForEach(0..<40) { i in
                    // cell button
                    Button(action: {
                        // navigate to detail
                        navigateToDetail(index: i)
                    }) {
                        // cell content
                        cellContent(index: i)
                    }
                    .buttonStyle(.plain)
                    .scrollTransition(axis: .vertical) { effect, phase in
                        effect
                            .scaleEffect(phase.isIdentity ? 1 : 0.95)
                            .opacity(phase.isIdentity ? 1 : 0.6)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
    }
    
    // cell content view
    private func cellContent(index: Int) -> some View {
        // cell container
        HStack {
            // cell label
            Text("Item \(index)")
            
            // spacer to push chevron
            Spacer()
            
            // chevron indicator
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        // cell background
        .background {
            // rounded rectangle
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.gray.opacity(0.1))
        }
    }
    
    // destination content view
    private func destinationContent(for destination: String) -> some View {
        // detail container
        VStack(spacing: 20) {
            // detail label
            Text(destination)
                .font(.title2)
            
            // spacer to fill
            Spacer()
        }
        .padding(.top, 70)
        .frame(maxWidth: .infinity)
        .navigationBarHidden(true)
    }
    
    // drag gesture for drawer
    private var dragGesture: some Gesture {
        // create drag gesture
        DragGesture()
            // handle drag change
            .onChanged { value in
                // update position from drag
                updatePositionFromDrag(translation: value.translation)
            }
            // handle drag end
            .onEnded { _ in
                // snap to nearest position
                snapToNearestPosition()
            }
    }
    
    // update position from drag translation
    private func updatePositionFromDrag(translation: CGSize) -> Void {
        // calculate new height
        let newHeight: CGFloat = last.height + translation.height
        
        // update position state
        position = CGSize(width: 0, height: newHeight)
    }
    
    // snap to nearest position
    private func snapToNearestPosition() -> Void {
        // find closest snap position
        let target: CGFloat = findClosestSnapPosition()
        
        // animate to target
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            // update position height
            position.height = target
            
            // update last height
            last.height = target
        }
    }
    
    // find closest snap position
    private func findClosestSnapPosition() -> CGFloat {
        // get current height
        let currentHeight: CGFloat = position.height
        
        // find minimum distance snap
        let closest: CGFloat = snaps.min(by: { first, second in
            // compare distances
            let distanceFirst: CGFloat = abs(first - currentHeight)
            let distanceSecond: CGFloat = abs(second - currentHeight)
            return distanceFirst < distanceSecond
        }) ?? 0
        
        return closest
    }
    
    // toggle drawer position
    private func toggleDrawer() -> Void {
        // get first snap
        let firstSnap: CGFloat = snaps[0]
        
        // get second snap
        let secondSnap: CGFloat = snaps[1]
        
        // determine target
        let target: CGFloat = (position.height == firstSnap) ? secondSnap : firstSnap
        
        // animate to target
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            // update position
            position.height = target
            
            // update last
            last.height = target
        }
    }
    
    // navigate to detail
    private func navigateToDetail(index: Int) -> Void {
        // create destination string
        let destination: String = "Item \(index)"
        
        // append to path
        path.append(destination)
    }
    
    // remove last path item
    private func removeLastPathItem() -> Void {
        // check if path has items
        let hasItems: Bool = !path.isEmpty
        
        // remove last if exists
        if hasItems {
            // remove last item
            path.removeLast()
        }
    }
}

#Preview {
    ContentView()
}
