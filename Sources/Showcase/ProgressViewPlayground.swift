// Copyright 2023–2026 Skip
import SwiftUI
#if SKIP
import androidx.compose.foundation.layout.size
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
#endif

struct ProgressViewPlayground: View {
    @State var wavyProgress = 0.5

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Indeterminate")
                    Spacer()
                    ProgressView()
                }
                HStack {
                    Text("Progress nil")
                    Spacer()
                    ProgressView(value: nil, total: 1)
                }
                HStack {
                    Text("Progress 0.5")
                    Spacer()
                    ProgressView(value: 0.5)
                }
                HStack {
                    Text("Indeterminate linear")
                    Spacer()
                    ProgressView()
                        .progressViewStyle(.linear)
                }
                HStack {
                    Text("Progress 0.5 circular")
                    Spacer()
                    ProgressView(value: 0.5)
                        .progressViewStyle(.circular)
                }
                HStack {
                    Text("Indeterminate, .tint(.red)")
                    Spacer()
                    ProgressView()
                        .tint(.red)
                }
                HStack {
                    Text("Progress 0.5, .tint(.red)")
                    Spacer()
                    ProgressView(value: 0.5)
                        .tint(.red)
                }

                // Labeled

                HStack {
                    ProgressView("Indeterminate")
                    Spacer()
                    ProgressView("Progress nil", value: nil, total: 1)
                }
                HStack {
                    ProgressView("Progress 0.5", value: 0.5)
                    Spacer()
                    ProgressView("Indeterminate linear")
                        .progressViewStyle(.linear)
                }
                HStack {
                    ProgressView("Progress 0.5 circular", value: 0.5)
                        .progressViewStyle(.circular)
                    Spacer()
                    ProgressView {
                        Text("Indeterminate")
                        Text(".tint(.red)")
                    }
                        .tint(.red)
                }
                ProgressView("Progress 0.5, .tint(.red)", value: 0.5)
                    .tint(.red)
                ProgressView(value: 2, total: 3) {
                    Text("2/3")
                    Divider()
                }

                #if os(Android)
                Text("Wavy (Material 3 Expressive)")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Nested progress modifiers replace the options inherited from this stack.
                VStack(spacing: 16) {
                    HStack {
                        Text("Indeterminate")
                        Spacer()
                        ProgressView()
                    }
                    #if SKIP
                    HStack {
                        Text("Indeterminate, 40dp")
                        Spacer()
                        ProgressView()
                            .material3ProgressIndicator { $0.copy(wavy: true, modifier: Modifier.size(40.dp)) }
                    }
                    #endif
                    HStack {
                        Text("Indeterminate linear")
                        Spacer()
                        ProgressView()
                            .progressViewStyle(.linear)
                    }
                    HStack {
                        Text("Progress 0.5")
                        Spacer()
                        ProgressView(value: 0.5)
                    }
                    HStack {
                        Text("Progress 0.5 circular")
                        Spacer()
                        ProgressView(value: 0.5)
                            .progressViewStyle(.circular)
                    }
                    #if SKIP
                    HStack {
                        Text("Progress 0.5 circular, 40dp")
                        Spacer()
                        ProgressView(value: 0.5)
                            .progressViewStyle(.circular)
                            .material3ProgressIndicator { $0.copy(wavy: true, modifier: Modifier.size(40.dp)) }
                    }
                    #endif
                    HStack {
                        Text("Progress 0.5, .tint(.red)")
                        Spacer()
                        ProgressView(value: 0.5)
                            .tint(.red)
                    }
                    VStack {
                        Text("Default amplitude: flat at 10% or less and 95% or more")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Slider(value: $wavyProgress, in: 0...1)
                        HStack {
                            ProgressView(value: wavyProgress)
                            ProgressView(value: wavyProgress)
                                .progressViewStyle(.circular)
                                #if SKIP
                                .material3ProgressIndicator { $0.copy(wavy: true, modifier: Modifier.size(40.dp)) }
                                #endif
                        }
                    }
                    VStack(alignment: .leading) {
                        Text("8dp gap, standard and wavy")
                        #if SKIP
                        HStack {
                            VStack {
                                ProgressView(value: 0.5)
                                    .material3ProgressIndicator { $0.copy(gapSize: 8.dp) }
                                ProgressView(value: 0.5)
                                    .material3ProgressIndicator { $0.copy(wavy: true, gapSize: 8.dp) }
                            }
                            ProgressView(value: 0.5)
                                .progressViewStyle(.circular)
                                .material3ProgressIndicator { $0.copy(wavy: true, modifier: Modifier.size(40.dp), gapSize: 8.dp) }
                        }
                        #else
                        ProgressView(value: 0.5)
                            .material3ProgressIndicator { $0.copy(gapSize: 8) }
                        ProgressView(value: 0.5)
                            .material3ProgressIndicator { $0.copy(wavy: true, gapSize: 8) }
                        #endif
                    }
                    HStack {
                        Text("Constant amplitude, double wavelength")
                        Spacer()
                        ProgressView(value: 0.5)
                            .material3ProgressIndicator { options in
                                options.copy(wavy: true, amplitude: { _ in Float(1.0) }, wavelength: options.wavelength * 2)
                            }
                    }
                    HStack {
                        Text("Indeterminate linear, amplitude 0.5, slow")
                        Spacer()
                        ProgressView()
                            .progressViewStyle(.linear)
                            .material3ProgressIndicator { options in
                                options.copy(wavy: true, indeterminateAmplitude: Float(0.5), waveSpeed: options.wavelength / 4)
                            }
                    }
                }
                .material3ProgressIndicator { $0.copy(wavy: true) }
                #endif
            }
            .padding()
        }
        .toolbar {
            PlaygroundSourceLink(file: "ProgressViewPlayground.swift")
        }
    }
}
