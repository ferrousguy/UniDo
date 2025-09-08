//
//  TodoList.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import Foundation

struct TodoList: Identifiable, Codable, Equatable {
  var id = UUID()
  var name: String
  var ownerId: String
  var sharedWith: [String] = []
  var todos: [Todo] = []
  var createdAt = Date()
  
  var isShared: Bool { !sharedWith.isEmpty }
}
