//
//  State.swift
//  RickAndMorty
//
//  Created by Gabriel Maciel on 1/15/26.
//

enum ViewState {
    case loading
    case presenting
    case empty
    case error(error: Error)
}
