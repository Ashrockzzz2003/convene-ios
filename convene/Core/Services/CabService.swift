//
//  CabService.swift
//  convene
//
//  Compatibility aliases — the Transport API surface now lives in
//  TransportService.swift. Kept so existing call sites (AppState,
//  transport view models) keep compiling unchanged.
//

import Foundation

typealias CabService = TransportService
typealias MockCabService = MockTransportService
typealias CabServiceError = TransportServiceError
