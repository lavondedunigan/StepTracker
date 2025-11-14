//
//  PedometerViewModel.swift
//  StepTracker
//
//  Created by Lavonde Dunigan on 11/6/25.
//
import Foundation
import CoreMotion

final class PedometerViewModel: ObservableObject {
    @Published var stepCount: Int = 0
    @Published var distance: Double = 0
    @Published var floorsAscended: Int = 0
    @Published var floorsDescended: Int = 0
    @Published var error: Error?

    private let pedometer = CMPedometer()
    private var startDate: Date?

    func startCounting() {
        guard CMPedometer.isStepCountingAvailable() else {
            self.error = NSError(
                domain: "Pedometer",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Step counting not available on this device."]
            )
            return
        }

        startDate = Date()

        pedometer.startUpdates(from: startDate!) { [weak self] data, err in
            DispatchQueue.main.async {
                if let err = err {
                    self?.error = err
                    return
                }

                guard let data = data else { return }

                self?.stepCount = data.numberOfSteps.intValue
                self?.distance = data.distance?.doubleValue ?? 0
                self?.floorsAscended = data.floorsAscended?.intValue ?? 0
                self?.floorsDescended = data.floorsDescended?.intValue ?? 0
            }
        }
    }

    func stopCounting() {
        pedometer.stopUpdates()
    }

    func reset() {
        stopCounting()
        stepCount = 0
        distance = 0
        floorsAscended = 0
        floorsDescended = 0
        error = nil
        startCounting()
    }


    func fetchTodaysSteps() {
        guard CMPedometer.isStepCountingAvailable() else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())

        pedometer.queryPedometerData(from: startOfDay, to: Date()) { [weak self] data, err in
            DispatchQueue.main.async {
                if let err = err {
                    self?.error = err
                    return
                }

                guard let data = data else { return }

                self?.stepCount = data.numberOfSteps.intValue
                self?.distance = data.distance?.doubleValue ?? 0
                self?.floorsAscended = data.floorsAscended?.intValue ?? 0
                self?.floorsDescended = data.floorsDescended?.intValue ?? 0
            }
        }
    }
}
