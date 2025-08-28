//
//  TodoStore.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

@Observable
class TodoStore {
  private(set) var lists: [TodoList] = []
  private(set) var isLoading = false
  private(set) var lastError: String?
  
  func appendList(_ list: TodoList) {
    lists.append(list)
  }
  
  func removeList(_ list: TodoList) {
    lists.removeAll { $0.id == list.id }
  }
  
  func updateList(_ list: TodoList) {
    if let index = lists.firstIndex(where: { $0.id == list.id }) {
      lists[index] = list
    }
  }
  
  func getList(_ id: UUID) -> TodoList? {
    lists.first { $0.id == id }
  }
  
  func setLoading(_ loading: Bool) {
    isLoading = loading
  }
  
  func setError(_ error: String?) {
    lastError = error
  }  
}
