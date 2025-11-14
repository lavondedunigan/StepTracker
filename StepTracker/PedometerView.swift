//
//  PedometerView.swift
//  StepTracker
//
//  Created by Lavonde Dunigan on 11/6/25.
//
import SwiftUI
import CoreMotion

struct PedometerView: View {
    @StateObject private var viewModel = PedometerViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Steps")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text("\(viewModel.stepCount)")
                .font(.largeTitle)
                .bold()
            
            if let error = viewModel.error {
                Text("Error: \(error.localizedDescription)")
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            
            Button(action: {
                viewModel.reset()
            }) {
                Text("Reset Counter")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue.cornerRadius(8))
            }
        }
        .padding()
        .onAppear {
            viewModel.startCounting()
        }
        .onDisappear {
            viewModel.stopCounting()
        }
    }
}

class PedometerViewModel: ObservableObject {
    @Published var stepCount: Int = 0
    @Published var error: Error?
    
    private let pedometer = CMPedometer()
    private var startDate: Date?
    
    func startCounting() {
        guard CMPedometer.isStepCountingAvailable() else {
            self.error = NSError(domain: "Pedometer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Step counting not available"])
            return
        }
        
        startDate = Date()
        pedometer.startUpdates(from: startDate!) { [weak self] data, err in
            DispatchQueue.main.async {
                if let err = err {
                    self?.error = err
                } else if let data = data {
                    self?.stepCount = data.numberOfSteps.intValue
                }
            }
        }
    }
    
    func stopCounting() {
        pedometer.stopUpdates()
    }
    
    func reset() {
        stopCounting()
        stepCount = 0
        error = nil
        // restart from now:
        startCounting()
    }
}
