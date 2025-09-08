//
//  DebugPanelView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/28/25.
//

import SwiftUI

struct DebugPanelView: View {
  @Environment(TodoStore.self) var store
  @Environment(\.dismiss) var dismiss
  
  var body: some View {
    NavigationStack {
      VStack {
        // State Inspector
        Form {
          Section("Current State") {
            LabeledContent("Lists", value: "\(store.state.lists.count)")
            LabeledContent("Total Todos", value: "\(store.state.totalTodos)")
            LabeledContent("Is Loading", value: store.state.isLoading ? "Yes" : "No")
            if let error = store.state.lastError {
              LabeledContent("Error", value: error)
                .foregroundColor(.red)
            }
            if let pending = store.state.pendingAction {
              LabeledContent("Pending Action", value: "\(pending)")
                .foregroundColor(.orange)
            }
          }
          
          Section("Time Travel") {
            Button("Undo Last Action") {
              store.undo()
            }
            .disabled(!store.canUndo)
            
            Button("Clear All Data") {
              store.dispatch(.setError(nil))
              // Dispatch multiple deletes
              for list in store.state.lists {
                store.dispatch(.deleteList(
                  id: list.id,
                  userId: "debug"
                ))
              }
            }
            .foregroundColor(.red)
          }
          
          Section("Test Actions") {
            Button("Create Test List") {
              store.dispatch(.createList(
                name: "Test \(Date().timeIntervalSince1970)",
                userId: "debug"
              ))
            }
            
            Button("Trigger Error") {
              store.dispatch(.setError("This is a test error"))
            }
            
            Button("Toggle Loading") {
              store.dispatch(.setLoading(!store.state.isLoading))
            }
          }
        }
      }
      .navigationTitle("Debug Panel")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Done") {
            dismiss()
          }
        }
      }
    }
  }
}
