//
//  TodoListsView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListsView: View {
  @Environment(TodoStore.self) var todoStore
  @Environment(AuthService.self) var authService
  @Environment(\.requireAuth) var requireAuth
  @Environment(\.performAsync) var performAsync
  
  @State private var showingCreateList = false
  @State private var newListName = ""
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(todoStore.lists) { list in
          NavigationLink(destination: TodoListDetailView(list: list)) {
            TodoListRow(list: list)
          }
        }
        .onDelete { indexSet in
          requireAuth {
            guard let user = authService.currentUser else { return }
            indexSet.forEach { index in
              _ = todoStore.deleteList(todoStore.lists[index], userId: user.id.uuidString)
            }
          }
        }
      }
      .navigationTitle("Todo Lists")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Add List") {
            requireAuth {
              showingCreateList = true
            }
          }
        }
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Logout") {
            authService.logout()
          }
        }
      }
      .alert("New List", isPresented: $showingCreateList) {
        TextField("List name", text: $newListName)
        
        Button("Create") {
          requireAuth {
            guard let user = authService.currentUser else { return }
            _ = todoStore.createList(name: newListName, userId: user.id.uuidString)
            newListName = ""
          }
        }
        
        Button("Cancel", role: .cancel) {
          newListName = ""
        }
      }
    }
  }
}
