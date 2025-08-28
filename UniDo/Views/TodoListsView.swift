//
//  TodoListsView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListsView: View {
  @Environment(TodoStore.self) var store
  @Environment(ActionDispatcher.self) var dispatcher
  @Environment(AuthService.self) var authService
  
  @State private var showingCreateList = false
  @State private var newListName = ""
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(store.lists) { list in
          NavigationLink(destination: TodoListDetailView(list: list)) {
            TodoListRow(list: list)
          }
        }
        .onDelete { indexSet in
          indexSet.forEach { index in
            let list = store.lists[index]
            Task {
              await dispatcher.dispatch(
                DeleteListAction(
                  list: list,
                  userId: "" // filled by dispatcher
                )
              )
            }
          }
        }
      }
      .navigationTitle("Todo Lists")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Add List") {
            showingCreateList = true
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
          Task {
            await dispatcher.dispatch(
              CreateListAction(
                name: newListName,
                userId: "" // filled by dispatcher
              )
            )
          }
        }
        
        Button("Cancel", role: .cancel) {
          newListName = ""
        }
      }
      .overlay {
        if dispatcher.isExecuting {
          ProgressView()
            .scaleEffect(1.5)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black.opacity(0.2))
        }
      }
    }
  }
}
