// Copyright 2023–2026 Skip
import SwiftUI

struct SymbolPlayground: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                symbolRow("person.crop.square")
                symbolRow("person.crop.circle")
                symbolRow("plus.circle.fill")
                symbolRow("plus")
                symbolRow("arrow.left")
                symbolRow("arrowtriangle.down.fill")
                symbolRow("arrow.forward")
                symbolRow("wrench")
                symbolRow("phone")
                symbolRow("bubble")
                symbolRow("message")
                symbolRow("checkmark.circle")
                symbolRow("checkmark")
                symbolRow("xmark")
                symbolRow("pencil")
                symbolRow("calendar")
                symbolRow("trash")
                symbolRow("envelope")
                symbolRow("arrow.forward.square")
                symbolRow("safari")
                symbolRow("face.smiling")
                symbolRow("heart")
                symbolRow("heart.fill")
                symbolRow("exclamationmark.bubble")
                symbolRow("rectangle.grid.2x2")
                symbolRow("house")
                symbolRow("info.circle")
                symbolRow("chevron.down")
                symbolRow("chevron.left")
                symbolRow("chevron.right")
                symbolRow("chevron.up")
                symbolRow("list.bullet")
                symbolRow("location")
                symbolRow("lock")
                symbolRow("line.3.horizontal")
                symbolRow("ellipsis")
                symbolRow("bell")
                symbolRow("person")
                symbolRow("mappin.circle")
                symbolRow("play")
                symbolRow("arrow.clockwise.circle")
                symbolRow("square.and.arrow.down")
                symbolRow("magnifyingglass")
                symbolRow("paperplane")
                symbolRow("gearshape")
                symbolRow("square.and.arrow.up")
                symbolRow("cart")
                symbolRow("ellipsis.bubble")
                symbolRow("star")
                symbolRow("hand.thumbsup")
                symbolRow("slider.horizontal.3")
                symbolRow("exclamationmark.triangle")
                symbolRow("person.crop.square.fill")
                symbolRow("person.crop.circle.fill")
                symbolRow("wrench.fill")
                symbolRow("phone.fill")
                symbolRow("checkmark.circle.fill")
                symbolRow("trash.fill")
                symbolRow("envelope.fill")
                symbolRow("house.fill")
                symbolRow("info.circle.fill")
                symbolRow("location.fill")
                symbolRow("lock.fill")
                symbolRow("bell.fill")
                symbolRow("person.fill")
                symbolRow("mappin.circle.fill")
                symbolRow("play.fill")
                symbolRow("paperplane.fill")
                symbolRow("gearshape.fill")
                symbolRow("square.and.arrow.up.fill")
                symbolRow("cart.fill")
                symbolRow("star.fill")
                symbolRow("hand.thumbsup.fill")
                symbolRow("exclamationmark.triangle.fill")
                Group { // Skip Fuse caps a ViewBuilder at 100 views
                    symbolRow("archivebox")
                    symbolRow("arrow.down")
                    symbolRow("arrow.up")
                    symbolRow("nosign")
                    symbolRow("photo.badge.exclamationmark")
                    symbolRow("line.3.horizontal.decrease.circle")
                    symbolRow("folder")
                    symbolRow("tray")
                    symbolRow("book")
                    symbolRow("network.slash")
                    symbolRow("arrow.clockwise")
                    symbolRow("arrow.trianglehead.clockwise.rotate.90")
                    symbolRow("minus.circle")
                    symbolRow("arrowshape.turn.up.left")
                    symbolRow("clock.badge.exclamationmark")
                    symbolRow("tag")
                    symbolRow("wifi.slash")
                    symbolRow("xmark.circle.fill")
                    symbolRow("line.3.horizontal.decrease.circle.fill")
                    symbolRow("message.badge.fill")
                    symbolRow("pause.fill")
                    symbolRow("person.2.fill")
                }
                HStack {
                    Text(".foregroundStyle(.red)")
                    Spacer()
                    Image(systemName: "star.fill")
                        .foregroundStyle(.red)
                }
                HStack {
                    Text(".tint(.red)")
                    Spacer()
                    Image(systemName: "star.fill")
                        .tint(.red)
                }
                HStack {
                    Text(".font(.title)")
                    Spacer()
                    Image(systemName: "star.fill")
                        .font(.title)
                }

                // Symbol Variants
                Divider()
                Text("Symbol Variants").font(.headline)

                HStack {
                    Text(".symbolVariant(.fill)")
                    Spacer()
                    Image(systemName: "heart")
                        .symbolVariant(.fill)
                }
                HStack {
                    Text(".symbolVariant(.circle)")
                    Spacer()
                    Image(systemName: "plus")
                        .symbolVariant(.circle)
                }
                HStack {
                    Text(".symbolVariant(.circle.fill)")
                    Spacer()
                    Image(systemName: "plus")
                        .symbolVariant(.circle.fill)
                }
                HStack {
                    Text(".symbolVariant(.square)")
                    Spacer()
                    Image(systemName: "arrow.forward")
                        .symbolVariant(.square)
                }
                HStack {
                    Text(".symbolVariant(.slash)")
                    Spacer()
                    Image(systemName: "bell")
                        .symbolVariant(.slash)
                }
                HStack {
                    Text("Combined: .circle.fill")
                    Spacer()
                    VStack {
                        Image(systemName: "plus")
                        Image(systemName: "minus")
                        Image(systemName: "xmark")
                    }
                    .symbolVariant(.circle.fill)
                }
            }
            .padding()
        }
        .toolbar {
            PlaygroundSourceLink(file: "SymbolPlayground.swift")
        }
    }

    func symbolRow(_ systemName: String) -> some View {
        HStack {
            Text(systemName)
            Spacer()
            Image(systemName: systemName)
        }
    }
}
