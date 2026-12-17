// Copyright 2023–2026 Skip
import SwiftUI

struct GesturePlayground: View {
    @State private var tapPosition: CGPoint = .zero
    @State private var doubleTapPosition: CGPoint = .zero
    @State private var longPressCount = 0
    @State private var dragOffset: CGSize = .zero
    @State private var globalDragOffset: CGSize = .zero
    #if !SKIP // Skip Fuse only for now
    @GestureState(initialValue: .zero, resetTransaction: Transaction(animation: .default)) private var gestureStateDragOffset: CGSize
    #endif
    @State private var magnification: CGFloat = 1.0
    @State private var rotation: Angle = .degrees(0.0)
    @State private var isTouchDown = false

    @State private var combinedTapPosition: CGPoint = .zero
    @State private var combinedDoubleTapPosition: CGPoint = .zero
    @State private var combinedLongPressCount = 0
    @State private var combinedDragOffset: CGSize = .zero
    @State private var combinedMagnification: CGFloat = 1.0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("onTapGesture: (\(Int(tapPosition.x)), \(Int(tapPosition.y)))")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .onTapGesture {
                            tapPosition = $0
                        }
                }
                HStack {
                    Text("TapGesture: (\(Int(tapPosition.x)), \(Int(tapPosition.y)))")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .gesture(
                            TapGesture()
                                .onEnded { _ in tapPosition = CGPoint(x: -1, y: -1) }
                        )
                }
                HStack {
                    Text(".onTapGesture(2): (\(Int(doubleTapPosition.x)), \(Int(doubleTapPosition.y)))")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .onTapGesture(count: 2) {
                            doubleTapPosition = $0
                        }
                }
                HStack {
                    Text("Tap(2): (\(Int(doubleTapPosition.x)), \(Int(doubleTapPosition.y)))")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .gesture(
                            TapGesture(count: 2)
                                .onEnded { _ in doubleTapPosition = CGPoint(x: -1, y: -1) }
                        )
                }
                HStack {
                    Text(".onLongPressGesture: \(longPressCount)")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .onLongPressGesture {
                            longPressCount += 1
                        } onPressingChanged: { val in
                            logger.log("LongPress onChanged: \(val)")
                        }
                }
                HStack {
                    Text("LongPress: \(longPressCount)")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .gesture(
                            LongPressGesture()
                                .onChanged { val in logger.log("LongPress onChanged: \(val)") }
                                .onEnded { _ in longPressCount += 1 }
                        )
                }
                HStack {
                    Text("Drag")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .offset(dragOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { val in
                                    dragOffset = val.translation
                                    logger.info("Drag position: (\(val.location.x), \(val.location.y))")
                                }
                                .onEnded { _ in withAnimation { dragOffset = .zero } }
                        )
                }
                HStack {
                    Text("Global Drag")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .offset(globalDragOffset)
                        .gesture(
                            DragGesture(coordinateSpace: .global)
                                .onChanged { val in
                                    globalDragOffset = val.translation
                                    logger.info("Drag position: (\(val.location.x), \(val.location.y))")
                                }
                                .onEnded { _ in withAnimation { globalDragOffset = .zero } }
                        )
                }
                #if !SKIP
                HStack {
                    Text("GestureState Drag")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .offset(gestureStateDragOffset)
                        .gesture(
                            DragGesture()
                                .updating($gestureStateDragOffset) { val, state, _ in
                                    state = val.translation
                                    logger.info("Drag position: (\(val.location.x), \(val.location.y))")
                                }
                        )
                }
                #endif
                HStack {
                    Text("Touch")
                    Spacer()
                    Rectangle()
                        .fill(isTouchDown ? Color.green : Color.red)
                        .frame(width: 150, height: 150)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in isTouchDown = true }
                                .onEnded { _ in isTouchDown = false }
                        )
                }
                HStack {
                    Text("Disabled tap: (\(Int(tapPosition.x)), \(Int(tapPosition.y)))")
                    Spacer()
                    Color.red
                        .frame(width: 150, height: 150)
                        .onTapGesture {
                            tapPosition = $0
                        }
                        .disabled(true)
                }
                VStack {
                    Text("Magnify")
                    Color.red
                        .frame(width: 150, height: 150)
                        .scaleEffect(magnification)
                        .gesture(
                            MagnifyGesture()
                                .onChanged { val in
                                    magnification = val.magnification
                                }
                                .onEnded { _ in withAnimation { magnification = 1.0 } }
                        )
                }
                VStack {
                    Text("Rotate")
                    Color.red
                        .frame(width: 150, height: 150)
                        .rotationEffect(rotation)
                        .gesture(
                            RotateGesture()
                                .onChanged { val in
                                    rotation = val.rotation
                                }
                                .onEnded { _ in withAnimation { rotation = .degrees(0.0) } }
                        )
                }
                VStack {
                    VStack(alignment: .leading) {
                        Text("Tap: (\(Int(combinedTapPosition.x)), \(Int(combinedTapPosition.y)))")
                        Text("Double tap: (\(Int(combinedDoubleTapPosition.x)), \(Int(combinedDoubleTapPosition.y)))")
                        Text("Long press: \(combinedLongPressCount)")
                        Text("Drag, Magnify")
                    }
                    Color.red
                        .frame(width: 150, height: 150)
                        .offset(combinedDragOffset)
                        .scaleEffect(combinedMagnification)
                        .gesture(
                            DragGesture()
                                .onChanged { val in combinedDragOffset = val.translation }
                                .onEnded { _ in withAnimation { combinedDragOffset = .zero } }
                        )
                        .gesture(
                            MagnifyGesture()
                                .onChanged { val in
                                    combinedMagnification = val.magnification
                                }
                                .onEnded { _ in withAnimation { combinedMagnification = 1.0 } }
                        )
                        .onTapGesture(count: 2) {
                            combinedDoubleTapPosition = $0
                        }
                        .onTapGesture {
                            combinedTapPosition = $0
                        }
                        .onLongPressGesture {
                            combinedLongPressCount += 1
                        }
                }
                Spacer(minLength: 300)
            }
            .padding()
        }
        .toolbar {
            PlaygroundSourceLink(file: "GesturePlayground.swift")
        }
    }
}
