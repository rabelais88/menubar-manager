//
//  MenuBarItemRulesView.swift
//  MenubarManager
//

import AppKit
import SwiftUI

/// Lets the user pin apps to a section by ID, and shows the IDs of the
/// running apps and the menu bar items that are always shown.
struct MenuBarItemRulesView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var itemManager: MenuBarItemManager

    @State private var newID = ""
    @State private var newSection = MenuBarSection.Name.hidden
    @State private var bulkSection = MenuBarSection.Name.hidden
    @State private var isMovingAll = false
    @State private var runningApps = [RunningApp]()

    private struct RunningApp: Identifiable {
        let id: String
        let name: String
    }

    private var rules: [(id: String, section: MenuBarSection.Name)] {
        itemManager.sectionRules
            .map { (id: $0.key, section: $0.value) }
            .sorted { $0.id < $1.id }
    }

    /// Items that stay in the menu bar and can't be hidden or moved.
    private var persistentItems: [MenuBarItem] {
        itemManager.itemCache.allItems.filter { !$0.canBeHidden || !$0.isMovable }
    }

    /// Items currently in the menu bar that can be managed.
    private var managedItems: [MenuBarItem] {
        itemManager.itemCache.managedItems.filter { $0.owningApplication != .current }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            rulesSection
            menuBarItemsSection
            runningAppsSection
            persistentItemsSection
        }
        .onAppear(perform: reloadRunningApps)
    }

    // MARK: Rules

    @ViewBuilder
    private var rulesSection: some View {
        sectionTitle("Manual Rules", subtitle: "Pin an app by ID, even if it isn't running right now.")

        IceGroupBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    TextField("App ID (e.g. com.apple.Safari)", text: $newID)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(addRule)
                    sectionPicker(selection: $newSection)
                    Button("Add", action: addRule)
                        .disabled(newID.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                ForEach(rules, id: \.id) { rule in
                    HStack {
                        Text(rule.id)
                            .textSelection(.enabled)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        sectionPicker(selection: Binding(
                            get: { rule.section },
                            set: { itemManager.setSectionRule(id: rule.id, section: $0) }
                        ))
                        Button {
                            itemManager.removeSectionRule(id: rule.id)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func sectionPicker(selection: Binding<MenuBarSection.Name>) -> some View {
        Picker("Section", selection: selection) {
            ForEach(MenuBarSection.Name.allCases, id: \.self) { name in
                Text(name.displayString).tag(name)
            }
        }
        .labelsHidden()
        .fixedSize()
    }

    // MARK: Lists

    @ViewBuilder
    private var menuBarItemsSection: some View {
        HStack {
            sectionTitle("Items in the Menu Bar", subtitle: "Items currently managed by MenubarManager.")
            Spacer()
            sectionPicker(selection: $bulkSection)
            Button("Move All") {
                isMovingAll = true
                Task {
                    await itemManager.moveItems(managedItems, toSection: bulkSection)
                    isMovingAll = false
                }
            }
            .disabled(isMovingAll || managedItems.isEmpty)
        }
        IceGroupBox {
            if managedItems.isEmpty {
                Text("None")
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(managedItems, id: \.info) { item in
                        HStack {
                            Text(item.displayName)
                            Spacer()
                            Text(item.info.description)
                                .font(.system(.callout, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            sectionPicker(selection: Binding(
                                get: { itemManager.itemCache.section(for: item) ?? .visible },
                                set: { newSection in
                                    Task { await itemManager.moveItem(item, toSection: newSection) }
                                }
                            ))
                            .disabled(!item.isMovable)
                            Button {
                                newID = item.info.namespace.rawValue
                            } label: {
                                Image(systemName: "plus.circle")
                            }
                            .buttonStyle(.borderless)
                            .help("Use this ID for a new rule")
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var runningAppsSection: some View {
        HStack {
            sectionTitle("Running Apps", subtitle: "Apps that are open right now.")
            Spacer()
            Button("Refresh", action: reloadRunningApps)
        }
        idList(runningApps.map { (name: $0.name, id: $0.id, ruleID: $0.id) })
    }

    @ViewBuilder
    private var persistentItemsSection: some View {
        sectionTitle("Always-Shown Icons", subtitle: "These icons stay in the menu bar and can't be hidden or moved.")
        idList(persistentItems.map { (name: $0.displayName, id: $0.info.description, ruleID: nil) })
    }

    @ViewBuilder
    private func idList(_ entries: [(name: String, id: String, ruleID: String?)]) -> some View {
        IceGroupBox {
            if entries.isEmpty {
                Text("None")
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(entries, id: \.id) { entry in
                        HStack {
                            Text(entry.name)
                            Spacer()
                            Text(entry.id)
                                .font(.system(.callout, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            if let ruleID = entry.ruleID {
                                Button {
                                    newID = ruleID
                                } label: {
                                    Image(systemName: "plus.circle")
                                }
                                .buttonStyle(.borderless)
                                .help("Use this ID for a new rule")
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.title3)
            Text(subtitle)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Actions

    private func addRule() {
        itemManager.setSectionRule(id: newID, section: newSection)
        newID = ""
    }

    private func reloadRunningApps() {
        runningApps = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0 != .current }
            .compactMap { app in
                app.bundleIdentifier.map { RunningApp(id: $0, name: app.localizedName ?? $0) }
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
