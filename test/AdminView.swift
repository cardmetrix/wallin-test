//
//  AdminView.swift
//  test
//
//  Created by Mac OS on 5/1/26.
//

import SwiftUI
import Foundation
import UIKit

struct AdminView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var tabNamespace
    @State private var activeTab: AdminDashboardTab = .dashboard
    @State private var isLoaded = false
    @State private var activeStudentFilter: AdminStudentFilter = .all
    @State private var studentSearchQuery = ""
    @State private var selectedStudentID: String?
    @State private var students = AdminStudent.sampleData
    @State private var activeStudentSheet: AdminStudentSheet?
    @State private var teacherSearchQuery = ""
    @State private var teachers = AdminTeacher.sampleData
    @State private var activeTeacherSheet: AdminTeacherSheet?
    @State private var courseSearchQuery = ""
    @State private var courses = AdminCourse.sampleData
    @State private var activeCourseSheet: AdminCourseSheet?
    @State private var activeMoreSection: AdminMoreSection?
    @State private var activePaymentFilter: AdminPaymentFilter = .pending
    @State private var payments = AdminPayment.sampleData
    @State private var activePaymentSheet: AdminPaymentSheet?
    @State private var scheduleDateFilter: AdminScheduleDateFilter = .all
    @State private var scheduleSessions = AdminScheduleSession.sampleData
    @State private var scheduleBlocks = AdminScheduleBlock.sampleData
    @State private var isScheduleConflictsVisible = false
    @State private var activeScheduleSheet: AdminScheduleSheet?
    @State private var activeSupportFilter: AdminSupportFilter = .open
    @State private var activeSupportCategory: AdminSupportCategory = .all
    @State private var supportTickets = AdminSupportTicket.sampleData
    @State private var activeSupportSheet: AdminSupportSheet?
    @State private var activeAgentCountryFilter: AdminAgentCountryFilter = .all
    @State private var agents = AdminAgent.sampleData
    @State private var activeAgentSheet: AdminAgentSheet?
    @State private var copiedAgentCode: String?

    private var isDarkMode: Bool { colorScheme == .dark }
    private var filteredStudents: [AdminStudent] {
        students.filter { student in
            let matchesFilter: Bool
            switch activeStudentFilter {
            case .all:
                matchesFilter = true
            case .active:
                matchesFilter = student.status == "ACTIVE"
            case .inactive:
                matchesFilter = student.status == "INACTIVE"
            case .unpaid:
                matchesFilter = student.paymentStatus != "PAID"
            }

            guard matchesFilter else { return false }

            let query = studentSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !query.isEmpty else { return true }

            return student.name.lowercased().contains(query)
                || student.email.lowercased().contains(query)
                || student.id.lowercased().contains(query)
        }
    }
    private var filteredTeachers: [AdminTeacher] {
        teachers.filter { teacher in
            let query = teacherSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !query.isEmpty else { return true }

            return teacher.name.lowercased().contains(query)
                || teacher.subject.lowercased().contains(query)
        }
    }
    private var filteredCourses: [AdminCourse] {
        courses.filter { course in
            let query = courseSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !query.isEmpty else { return true }

            return course.name.lowercased().contains(query)
                || course.type.title.lowercased().contains(query)
                || course.status.title.lowercased().contains(query)
        }
    }
    private var filteredPayments: [AdminPayment] {
        payments.filter { payment in
            switch activePaymentFilter {
            case .pending:
                return payment.status == "PENDING"
            case .flagged:
                return payment.status == "FLAGGED"
            case .paid:
                return payment.status == "PAID"
            case .overdue:
                return payment.status == "OVERDUE"
            case .refunds:
                return payment.status == "REFUND"
            case .all:
                return true
            }
        }
    }
    private var filteredScheduleSessions: [AdminScheduleSession] {
        scheduleSessions.filter { session in
            scheduleDateFilter == .all || session.date == scheduleDateFilter.dateTitle
        }
    }
    private var filteredScheduleBlocks: [AdminScheduleBlock] {
        scheduleBlocks.filter { block in
            scheduleDateFilter == .all || block.day == scheduleDateFilter.dayIndex
        }
    }
    private var filteredSupportTickets: [AdminSupportTicket] {
        supportTickets.filter { ticket in
            let matchesStatus: Bool
            switch activeSupportFilter {
            case .open:
                matchesStatus = ticket.status == "OPEN"
            case .inProgress:
                matchesStatus = ticket.status == "IN PROGRESS"
            case .resolved:
                matchesStatus = ticket.status == "RESOLVED"
            case .all:
                matchesStatus = true
            }

            let matchesCategory = activeSupportCategory == .all || ticket.category == activeSupportCategory.ticketValue
            return matchesStatus && matchesCategory
        }
    }
    private var filteredAgents: [AdminAgent] {
        agents.filter { agent in
            activeAgentCountryFilter == .all || agent.country == activeAgentCountryFilter
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            background

            VStack(spacing: 0) {
                header

                ScrollView(.vertical, showsIndicators: false) {
                    content
                        .padding(.horizontal, 16)
                        .padding(.top, 18)
                        .padding(.bottom, 108)
                }
            }

            bottomBar
        }
        .onAppear {
            withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                isLoaded = true
            }
        }
        .sheet(item: $activeStudentSheet) { sheet in
            studentSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeTeacherSheet) { sheet in
            teacherSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeCourseSheet) { sheet in
            courseSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activePaymentSheet) { sheet in
            paymentSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeScheduleSheet) { sheet in
            scheduleSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeSupportSheet) { sheet in
            supportSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $activeAgentSheet) { sheet in
            agentSheet(sheet)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
        }
    }

    private var background: some View {
        LinearGradient(
            colors: isDarkMode
                ? [
                    Color(red: 0.05, green: 0.07, blue: 0.11),
                    Color(red: 0.08, green: 0.12, blue: 0.18)
                ]
                : [
                    Color(red: 0.96, green: 0.98, blue: 1.0),
                    Color(red: 0.91, green: 0.94, blue: 0.98)
                ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Wallin")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AdminPalette.blue)
                    .textCase(.uppercase)
                Text(activeTab.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(primaryText)
            }

            Spacer()

            Button {
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(secondaryText)
                    .frame(width: 42, height: 42)
                    .background(cardBackground, in: Circle())
                    .overlay(
                        Circle()
                            .fill(AdminPalette.red)
                            .frame(width: 9, height: 9)
                            .offset(x: 12, y: -12)
                    )
            }
            .buttonStyle(AdminPressableButtonStyle())

            Text("AS")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        colors: [AdminPalette.blue, AdminPalette.purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .background(.thinMaterial)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(borderColor)
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch activeTab {
        case .dashboard:
            dashboardPage
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        case .students:
            studentsPage
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        case .teachers:
            teachersManagementPage
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        case .courses:
            coursesPage
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        case .payments:
            morePage
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        }
    }

    private var dashboardPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            greetingCard
                .adminStagger(index: 0, isLoaded: isLoaded)
            statCards
                .adminStagger(index: 1, isLoaded: isLoaded)
            quickActions
                .adminStagger(index: 2, isLoaded: isLoaded)
            recentActivity
                .adminStagger(index: 3, isLoaded: isLoaded)
            classroomOccupancy
                .adminStagger(index: 4, isLoaded: isLoaded)
            topTeachersSection
                .adminStagger(index: 5, isLoaded: isLoaded)
        }
        .animation(.spring(response: 0.44, dampingFraction: 0.88), value: isLoaded)
    }

    private var greetingCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Admin Sarah")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Payment approvals, support queues, and class capacity are ready for review.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AdminPalette.greenSoft)
                    .frame(width: 48, height: 48)
                    .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
            }

            HStack(spacing: 10) {
                pill("847 students")
                pill("24 teachers")
                pill("15 tickets")
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [AdminPalette.blue, AdminPalette.blueDeep],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .shadow(color: AdminPalette.blue.opacity(isDarkMode ? 0.18 : 0.26), radius: 18, x: 0, y: 10)
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.white.opacity(0.14), in: Capsule())
    }

    private var statCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                statCard(stat)
                    .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
    }

    private func statCard(_ stat: AdminStat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Image(systemName: stat.symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        LinearGradient(colors: stat.gradient, startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 12)
                    )

                Spacer()

                HStack(spacing: 3) {
                    Image(systemName: stat.isPositive ? "arrow.up.right" : "arrow.down.right")
                    Text(stat.change)
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(stat.isPositive ? AdminPalette.green : AdminPalette.red)
            }

            Text(stat.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(secondaryText)
            Text(stat.value)
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
            if let subtitle = stat.subtitle {
                Text(subtitle)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(secondaryText)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 156, alignment: .topLeading)
        .background(stat.background.opacity(isDarkMode ? 0.22 : 1), in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("Quick Actions")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Array(AdminQuickAction.sampleData.enumerated()), id: \.element.id) { index, action in
                    Button {
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: action.symbol)
                                .font(.system(size: 22, weight: .bold))
                                .frame(width: 42, height: 42)
                                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
                            Text(action.title)
                                .font(.caption.weight(.black))
                            Text(action.subtitle)
                                .font(.caption2.weight(.medium))
                                .opacity(0.88)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
                        .padding(14)
                        .background(
                            LinearGradient(colors: action.gradient, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                    }
                    .buttonStyle(AdminPressableButtonStyle())
                    .adminStagger(index: index, isLoaded: isLoaded)
                }
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionHeader("Recent Activity")
                Spacer()
                Button("View all") {
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(AdminPalette.blue)
            }

            ForEach(Array(AdminActivity.sampleData.enumerated()), id: \.element.id) { index, activity in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: activity.symbol)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(activity.color)
                        .frame(width: 40, height: 40)
                        .background(activity.color.opacity(0.12), in: Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(activity.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text(activity.action)
                            .font(.caption)
                            .foregroundStyle(secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(activity.time)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(tertiaryText)
                    }

                    Spacer(minLength: 0)
                }
                .padding(12)
                .background(rowBackground, in: RoundedRectangle(cornerRadius: 16))
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var classroomOccupancy: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Classroom Occupancy")

            ForEach(Array(AdminClassroom.sampleData.enumerated()), id: \.element.id) { index, classroom in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(classroom.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Spacer()
                        Text("\(classroom.students)/\(classroom.total)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                    }

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(isDarkMode ? .white.opacity(0.10) : Color(red: 0.88, green: 0.91, blue: 0.95))
                            Capsule()
                                .fill(classroom.color)
                                .frame(width: isLoaded ? proxy.size.width * classroom.progress : 0)
                        }
                    }
                    .frame(height: 10)
                    .animation(.spring(response: 0.72, dampingFraction: 0.86).delay(Double(index) * 0.08), value: isLoaded)
                }
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var topTeachersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("Top Teachers")

            ForEach(Array(AdminTeacher.sampleData.prefix(2).enumerated()), id: \.element.id) { index, teacher in
                HStack(spacing: 12) {
                    Text(teacher.avatar)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(
                            LinearGradient(colors: [AdminPalette.greenSoft, AdminPalette.green], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: Circle()
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(teacher.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text("\(teacher.students) students taught")
                            .font(.caption)
                            .foregroundStyle(secondaryText)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(AdminPalette.amber)
                        Text(String(format: "%.1f", teacher.rating))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                    }
                }
                .padding(12)
                .background(rowBackground, in: RoundedRectangle(cornerRadius: 16))
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var teachersManagementPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            teacherStats
                .adminStagger(index: 0, isLoaded: isLoaded)
            teachersGridSection
                .adminStagger(index: 1, isLoaded: isLoaded)
        }
        .animation(.spring(response: 0.44, dampingFraction: 0.88), value: isLoaded)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: teacherSearchQuery)
    }

    @ViewBuilder
    private func teacherSheet(_ sheet: AdminTeacherSheet) -> some View {
        switch sheet {
        case .add:
            AdminTeacherFormSheet(title: "Add Teacher", submitTitle: "Create Teacher", teacher: nil) { teacher in
                teachers.insert(teacher, at: 0)
                activeTeacherSheet = nil
            }
        case .view(let teacher):
            teacherDetailSheet(teacher)
        case .edit(let teacher):
            AdminTeacherFormSheet(title: "Edit Teacher", submitTitle: "Update Teacher", teacher: teacher) { updatedTeacher in
                updateTeacher(updatedTeacher)
                activeTeacherSheet = nil
            }
        }
    }

    private func teacherDetailSheet(_ teacher: AdminTeacher) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: teacher.name, subtitle: teacher.subject, symbol: "person.badge.key.fill", color: AdminPalette.green)

                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        Text(teacher.avatar)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(AdminPalette.green, in: Circle())

                        VStack(alignment: .leading, spacing: 7) {
                            statusBadge(teacher.status, foreground: teacher.statusForeground, background: teacher.statusBackground)
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(AdminPalette.amber)
                                Text(String(format: "%.1f rating", teacher.rating))
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(primaryText)
                            }
                        }

                        Spacer()
                    }

                    HStack(spacing: 12) {
                        teacherMetric(label: "Students", value: "\(teacher.students)")
                        teacherMetric(label: "Classes", value: "\(teacher.classes)")
                    }
                    .padding(14)
                    .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                Button {
                    replaceTeacherSheet(with: .edit(teacher))
                } label: {
                    Label("Edit Teacher", systemImage: "pencil")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(AdminPalette.green, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(background)
    }

    private func replaceTeacherSheet(with sheet: AdminTeacherSheet) {
        activeTeacherSheet = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            activeTeacherSheet = sheet
        }
    }

    private func updateTeacher(_ teacher: AdminTeacher) {
        guard let index = teachers.firstIndex(where: { $0.id == teacher.id }) else { return }
        teachers[index] = teacher
    }

    private var teachersHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Teachers")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                    Text("Manage faculty, classes, and performance")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }

                Spacer()

                Button {
                    activeTeacherSheet = .add
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(secondaryText)
                        .frame(width: 42, height: 42)
                        .background(rowBackground, in: Circle())
                        .overlay(alignment: .topTrailing) {
                            Circle()
                                .fill(AdminPalette.green)
                                .frame(width: 9, height: 9)
                                .offset(x: -5, y: 5)
                        }
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(tertiaryText)
                TextField("Search anything...", text: $teacherSearchQuery)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !teacherSearchQuery.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            teacherSearchQuery = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(isDarkMode ? .white.opacity(0.08) : Color(red: 0.90, green: 0.93, blue: 0.97), in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
    }

    private var teacherStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminTeacherStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(secondaryText)
                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
    }

    private var teachersGridSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                Text("All Teachers")
                    .font(.title3.weight(.black))
                    .foregroundStyle(primaryText)

                Spacer()

                Button {
                    activeCourseSheet = .create
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .black))
                        Text("ADD TEACHER")
                            .font(.caption.weight(.black))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .frame(height: 38)
                    .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            if filteredTeachers.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(tertiaryText)
                    Text("No teachers found")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text("Try a different search.")
                        .font(.subheadline)
                        .foregroundStyle(secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .adminCard(isDarkMode: isDarkMode)
            } else {
                LazyVGrid(columns: [GridItem(.flexible())], spacing: 14) {
                    ForEach(Array(filteredTeachers.enumerated()), id: \.element.id) { index, teacher in
                        teacherCard(teacher)
                            .adminStagger(index: index, isLoaded: isLoaded)
                    }
                }
            }
        }
        .padding(.top, 10)
    }

    private func teacherCard(_ teacher: AdminTeacher) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 12) {
                Text(teacher.avatar)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 62, height: 62)
                    .background(AdminPalette.green, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text(teacher.name)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(teacher.subject)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }

                Spacer(minLength: 8)

                statusBadge(teacher.status, foreground: teacher.statusForeground, background: teacher.statusBackground)
            }

            HStack(spacing: 12) {
                teacherMetric(label: "Students", value: "\(teacher.students)")
                teacherMetric(label: "Classes", value: "\(teacher.classes)")
            }
            .padding(14)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))

            HStack(spacing: 8) {
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(AdminPalette.amber)
                    }
                }

                Spacer()

                Text(String(format: "%.1f", teacher.rating))
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(primaryText)
            }

            HStack(spacing: 10) {
                Button {
                    activeTeacherSheet = .view(teacher)
                } label: {
                    Label("VIEW", systemImage: "eye.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(AdminPalette.blue, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(AdminPressableButtonStyle())

                Button {
                    activeTeacherSheet = .edit(teacher)
                } label: {
                    Label("EDIT", systemImage: "pencil")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func teacherMetric(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(secondaryText)
            Text(value)
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var coursesPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            courseStats
                .adminStagger(index: 0, isLoaded: isLoaded)
            coursesListSection
                .adminStagger(index: 1, isLoaded: isLoaded)
        }
        .animation(.spring(response: 0.44, dampingFraction: 0.88), value: isLoaded)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: courseSearchQuery)
    }

    @ViewBuilder
    private func courseSheet(_ sheet: AdminCourseSheet) -> some View {
        switch sheet {
        case .create:
            AdminCourseFormSheet(title: "Create Course", submitTitle: "Create Course", course: nil) { course in
                courses.insert(course, at: 0)
                activeCourseSheet = nil
            }
        case .view(let course):
            courseDetailSheet(course)
        case .edit(let course):
            AdminCourseFormSheet(title: "Edit Course", submitTitle: "Update Course", course: course) { updatedCourse in
                updateCourse(updatedCourse)
                activeCourseSheet = nil
            }
        case .classrooms(let course):
            courseClassroomsSheet(course)
        case .pricing(let course):
            AdminCoursePricingSheet(course: course) { updatedCourse in
                updateCourse(updatedCourse)
                activeCourseSheet = nil
            }
        }
    }

    private func courseDetailSheet(_ course: AdminCourse) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: course.name, subtitle: course.type.title, symbol: "book.closed.fill", color: AdminPalette.blue)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        statusBadge(course.status.title, foreground: course.status.foreground, background: course.status.background)
                        statusBadge(course.type.title, foreground: AdminPalette.blue, background: AdminPalette.blue.opacity(0.12))
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        courseMetric("Levels", "\(course.levels)", primaryText)
                        courseMetric("Sections", "\(course.sections)", primaryText)
                        courseMetric("Students", "\(course.students)", primaryText)
                        courseMetric("Revenue/Month", "ETB \(course.revenue.formatted())", AdminPalette.green)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("ETB \(course.pricePerMonth.formatted())")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(AdminPalette.green)
                        Text("Per Month")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                    }
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                HStack(spacing: 10) {
                    sheetActionButton(title: "Edit Course", symbol: "pencil", color: AdminPalette.green) {
                        replaceCourseSheet(with: .edit(course))
                    }
                    sheetActionButton(title: "Set Pricing", symbol: "dollarsign.circle.fill", color: AdminPalette.amber) {
                        replaceCourseSheet(with: .pricing(course))
                    }
                }
            }
            .padding(18)
        }
        .background(background)
    }

    private func courseClassroomsSheet(_ course: AdminCourse) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: "Classrooms", subtitle: course.name, symbol: "person.3.fill", color: AdminPalette.amber)

            VStack(spacing: 12) {
                sheetClassroomRow(title: "\(course.name) Level 1", sections: max(1, course.sections / max(course.levels, 1)), students: min(course.students, 160))
                sheetClassroomRow(title: "\(course.name) Level 2", sections: max(1, course.sections / max(course.levels, 1)), students: max(0, course.students / 3))
                if course.levels > 2 {
                    sheetClassroomRow(title: "\(course.name) Level 3", sections: max(1, course.sections - 2 * max(1, course.sections / max(course.levels, 1))), students: max(0, course.students / 4))
                }
            }

            Button {
                replaceCourseSheet(with: .edit(course))
            } label: {
                Label("Edit Levels and Sections", systemImage: "pencil")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(AdminPalette.amber, in: Capsule())
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(18)
        .background(background)
    }

    private func sheetClassroomRow(title: String, sections: Int, students: Int) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "rectangle.3.group.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(AdminPalette.amber)
                .frame(width: 40, height: 40)
                .background(AdminPalette.amber.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(primaryText)
                Text("\(sections) sections - \(students) students")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(secondaryText)
            }

            Spacer()
        }
        .padding(12)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private func replaceCourseSheet(with sheet: AdminCourseSheet) {
        activeCourseSheet = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            activeCourseSheet = sheet
        }
    }

    private func updateCourse(_ course: AdminCourse) {
        guard let index = courses.firstIndex(where: { $0.id == course.id }) else { return }
        courses[index] = course
    }

    private var coursesHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Courses")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                    Text("Manage programs, classrooms, and pricing")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }

                Spacer()

                Button {
                    activeCourseSheet = .create
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(AdminPalette.green, in: Circle())
                }
                .buttonStyle(AdminPressableButtonStyle())

                Button {
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(secondaryText)
                        .frame(width: 42, height: 42)
                        .background(rowBackground, in: Circle())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(tertiaryText)
                TextField("Search anything...", text: $courseSearchQuery)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !courseSearchQuery.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            courseSearchQuery = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(isDarkMode ? .white.opacity(0.08) : Color(red: 0.90, green: 0.93, blue: 0.97), in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
    }

    private var courseStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminCourseStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(secondaryText)
                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
    }

    private var coursesListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                Text("All Courses")
                    .font(.title3.weight(.black))
                    .foregroundStyle(primaryText)

                Spacer()

                Button {
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .black))
                        Text("CREATE")
                            .font(.caption.weight(.black))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .frame(height: 38)
                    .background(AdminPalette.green, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            if filteredCourses.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(tertiaryText)
                    Text("No courses found")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text("Try a different search.")
                        .font(.subheadline)
                        .foregroundStyle(secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .adminCard(isDarkMode: isDarkMode)
            } else {
                VStack(spacing: 14) {
                    ForEach(Array(filteredCourses.enumerated()), id: \.element.id) { index, course in
                        courseCard(course)
                            .adminStagger(index: index, isLoaded: isLoaded)
                    }
                }
            }
        }
        .padding(.top, 10)
    }

    private func courseCard(_ course: AdminCourse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AdminPalette.blue)
                    .frame(width: 58, height: 58)
                    .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 8) {
                    Text(course.name)
                        .font(.title3.weight(.black))
                        .foregroundStyle(primaryText)
                    HStack(spacing: 7) {
                        statusBadge(course.status.title, foreground: course.status.foreground, background: course.status.background)
                        statusBadge(course.type.title, foreground: AdminPalette.blue, background: AdminPalette.blue.opacity(0.12))
                    }
                    Text("\(course.levels) \(course.levels == 1 ? "Level" : "Levels") - \(course.sections) \(course.sections == 1 ? "Section" : "Sections") - \(course.students) Students Enrolled")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("ETB \(course.pricePerMonth.formatted())")
                    .font(.system(size: 27, weight: .black, design: .rounded))
                    .foregroundStyle(AdminPalette.green)
                Text("Per Month")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(secondaryText)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                courseMetric("Levels", "\(course.levels)", primaryText)
                courseMetric("Sections", "\(course.sections)", primaryText)
                courseMetric("Students", "\(course.students)", primaryText)
                courseMetric("Revenue/Month", "ETB \(course.revenue.formatted())", AdminPalette.green)
            }

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    courseActionButton("VIEW", symbol: "eye.fill", color: AdminPalette.blue) {
                        activeCourseSheet = .view(course)
                    }
                    courseActionButton("EDIT", symbol: "pencil", color: AdminPalette.green) {
                        activeCourseSheet = .edit(course)
                    }
                }
                HStack(spacing: 10) {
                    courseActionButton("CLASSROOMS", symbol: "person.3.fill", color: AdminPalette.amber) {
                        activeCourseSheet = .classrooms(course)
                    }
                    courseActionButton("PRICING", symbol: "dollarsign.circle.fill", color: secondaryText, filled: false) {
                        activeCourseSheet = .pricing(course)
                    }
                }
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func courseMetric(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.system(size: label == "Revenue/Month" ? 19 : 26, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 78)
        .padding(10)
        .background(rowBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private func courseActionButton(_ title: String, symbol: String, color: Color, filled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(filled ? .white : color)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(filled ? color : Color.clear, in: Capsule())
                .overlay(
                    Capsule()
                        .stroke(filled ? Color.clear : borderColor, lineWidth: 1.5)
                )
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var studentsPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            studentStats
                .adminStagger(index: 0, isLoaded: isLoaded)
            studentFilters
                .adminStagger(index: 1, isLoaded: isLoaded)
            studentsList
                .adminStagger(index: 2, isLoaded: isLoaded)
        }
        .animation(.spring(response: 0.44, dampingFraction: 0.88), value: isLoaded)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: activeStudentFilter)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: studentSearchQuery)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: selectedStudentID)
    }

    @ViewBuilder
    private func studentSheet(_ sheet: AdminStudentSheet) -> some View {
        switch sheet {
        case .add:
            AdminStudentFormSheet(title: "Add Student", submitTitle: "Create Student", student: nil) { student in
                students.insert(student, at: 0)
                selectedStudentID = student.id
                activeStudentSheet = nil
            }
        case .view(let student):
            studentDetailSheet(student)
        case .edit(let student):
            AdminStudentFormSheet(title: "Edit Student", submitTitle: "Update Student", student: student) { updatedStudent in
                updateStudent(updatedStudent)
                selectedStudentID = updatedStudent.id
                activeStudentSheet = nil
            }
        case .more(let student):
            studentMoreActionsSheet(student)
        }
    }

    private func studentDetailSheet(_ student: AdminStudent) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: student.name, subtitle: "ID: \(student.id)", symbol: "person.fill", color: AdminPalette.blue)

                VStack(alignment: .leading, spacing: 12) {
                    detailRow(symbol: "envelope.fill", text: student.email)
                    detailRow(symbol: "phone.fill", text: student.phone)
                    detailRow(symbol: "book.closed.fill", text: student.classroom)
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                HStack(spacing: 10) {
                    statusBadge(student.paymentStatus, foreground: student.paymentForeground, background: student.paymentBackground)
                    statusBadge(student.status, foreground: student.statusForeground, background: student.statusBackground)
                }

                Button {
                    replaceStudentSheet(with: .edit(student))
                } label: {
                    Label("Edit Student", systemImage: "pencil")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(AdminPalette.blue, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(background)
    }

    private func studentMoreActionsSheet(_ student: AdminStudent) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            sheetHeader(title: "Student Actions", subtitle: student.name, symbol: "ellipsis", color: AdminPalette.purple)

            VStack(spacing: 10) {
                sheetActionButton(title: "View Details", symbol: "eye.fill", color: AdminPalette.blue) {
                    replaceStudentSheet(with: .view(student))
                }
                sheetActionButton(title: "Edit Student", symbol: "pencil", color: AdminPalette.green) {
                    replaceStudentSheet(with: .edit(student))
                }
                sheetActionButton(title: student.paymentStatus == "PAID" ? "Mark Payment Pending" : "Mark Payment Paid", symbol: "creditcard.fill", color: AdminPalette.amber) {
                    updateStudent(student.withPaymentStatus(student.paymentStatus == "PAID" ? "PENDING" : "PAID"))
                    activeStudentSheet = nil
                }
                sheetActionButton(title: student.status == "ACTIVE" ? "Deactivate Student" : "Activate Student", symbol: "person.crop.circle.badge.checkmark", color: AdminPalette.purple) {
                    updateStudent(student.withStatus(student.status == "ACTIVE" ? "INACTIVE" : "ACTIVE"))
                    activeStudentSheet = nil
                }
                sheetActionButton(title: "Remove Student", symbol: "trash.fill", color: AdminPalette.red) {
                    deleteStudent(student)
                    activeStudentSheet = nil
                }
            }
        }
        .padding(18)
        .background(background)
    }

    private func sheetHeader(title: String, subtitle: String, symbol: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(color, in: RoundedRectangle(cornerRadius: 15))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(secondaryText)
            }
        }
    }

    private func sheetActionButton(title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(color)
                    .frame(width: 38, height: 38)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(primaryText)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tertiaryText)
            }
            .padding(12)
            .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private func replaceStudentSheet(with sheet: AdminStudentSheet) {
        activeStudentSheet = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            activeStudentSheet = sheet
        }
    }

    private func updateStudent(_ student: AdminStudent) {
        guard let index = students.firstIndex(where: { $0.id == student.id }) else { return }
        students[index] = student
    }

    private func deleteStudent(_ student: AdminStudent) {
        students.removeAll { $0.id == student.id }
        if selectedStudentID == student.id {
            selectedStudentID = nil
        }
    }

    private var studentsHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Students")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                    Text("Search and manage enrollment")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }

                Spacer()

                Button {
                    activeTeacherSheet = .add
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(AdminPalette.green, in: Circle())
                }
                .buttonStyle(AdminPressableButtonStyle())

                Button {
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(secondaryText)
                        .frame(width: 42, height: 42)
                        .background(rowBackground, in: Circle())
                        .overlay(alignment: .topTrailing) {
                            Circle()
                                .fill(AdminPalette.green)
                                .frame(width: 9, height: 9)
                                .offset(x: -5, y: 5)
                        }
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(tertiaryText)
                TextField("Search anything...", text: $studentSearchQuery)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !studentSearchQuery.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            studentSearchQuery = ""
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(isDarkMode ? .white.opacity(0.08) : Color(red: 0.90, green: 0.93, blue: 0.97), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(borderColor, lineWidth: 1)
            )
        }
    }

    private var studentStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminStudentStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(secondaryText)
                    Text(stat.value)
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: isLoaded)
            }
        }
    }

    private var studentFilters: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AdminStudentFilter.allCases) { filter in
                        Button {
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                                activeStudentFilter = filter
                            }
                        } label: {
                            Text(filter.title)
                                .font(.caption.weight(.black))
                                .foregroundStyle(activeStudentFilter == filter ? .white : secondaryText)
                                .padding(.horizontal, 15)
                                .frame(height: 36)
                                .background(activeStudentFilter == filter ? AdminPalette.blue : rowBackground, in: Capsule())
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }
                }
                .padding(.vertical, 1)
            }

            Button {
                activeStudentSheet = .add
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                    Text("ADD STUDENT")
                        .font(.caption.weight(.black))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(AdminPalette.blue, in: Capsule())
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    @ViewBuilder
    private var studentsList: some View {
        if filteredStudents.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(tertiaryText)
                Text("No students found")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(primaryText)
                Text("Try a different search or filter.")
                    .font(.subheadline)
                    .foregroundStyle(secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .adminCard(isDarkMode: isDarkMode)
        } else {
            VStack(spacing: 0) {
                ForEach(Array(filteredStudents.enumerated()), id: \.element.id) { index, student in
                    studentCard(student)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            selectedStudentID == student.id ? AdminPalette.blue.opacity(isDarkMode ? 0.16 : 0.06) : Color.clear
                        )
                        .overlay(alignment: .bottom) {
                            if student.id != filteredStudents.last?.id {
                                Rectangle()
                                    .fill(borderColor)
                                    .frame(height: 1)
                                    .padding(.leading, 72)
                            }
                        }
                        .adminStagger(index: index, isLoaded: isLoaded)
                }
            }
            .adminCard(isDarkMode: isDarkMode)
        }
    }

    private func studentCard(_ student: AdminStudent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(student.avatar)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(AdminPalette.blue, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text(student.name)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text("ID: \(student.id)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(tertiaryText)
                    Text(student.classroom)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 6)

                Button {
                    activeStudentSheet = .more(student)
                } label: {
                    Image(systemName: selectedStudentID == student.id ? "chevron.up" : "ellipsis")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(secondaryText)
                        .frame(width: 34, height: 34)
                        .background(rowBackground, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            HStack(spacing: 8) {
                statusBadge(student.paymentStatus, foreground: student.paymentForeground, background: student.paymentBackground)
                statusBadge(student.status, foreground: student.statusForeground, background: student.statusBackground)
            }

            if selectedStudentID == student.id {
                VStack(alignment: .leading, spacing: 10) {
                    Divider()
                    detailRow(symbol: "envelope.fill", text: student.email)
                    detailRow(symbol: "phone.fill", text: student.phone)

                    HStack(spacing: 10) {
                        studentActionButton(symbol: "eye.fill", title: "View") {
                            activeStudentSheet = .view(student)
                        }
                        studentActionButton(symbol: "pencil", title: "Edit") {
                            activeStudentSheet = .edit(student)
                        }
                        studentActionButton(symbol: "ellipsis", title: "More") {
                            activeStudentSheet = .more(student)
                        }
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                selectedStudentID = selectedStudentID == student.id ? nil : student.id
            }
        }
    }

    private func detailRow(symbol: String, text: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(tertiaryText)
                .frame(width: 18)
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundStyle(secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    private func statusBadge(_ title: String, foreground: Color, background: Color) -> some View {
        Text(title)
            .font(.caption2.weight(.black))
            .foregroundStyle(foreground)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(background, in: Capsule())
    }

    private func studentActionButton(symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                Text(title)
            }
            .font(.caption.weight(.bold))
            .foregroundStyle(secondaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var morePage: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let section = activeMoreSection {
                moreDetailPage(section)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                moreCardsPage
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.40, dampingFraction: 0.86), value: activeMoreSection)
    }

    private var moreCardsPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("More")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(primaryText)
                .adminStagger(index: 0, isLoaded: isLoaded)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Array(AdminMoreSection.allCases.enumerated()), id: \.element.id) { index, section in
                    Button {
                        activeMoreSection = section
                    } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            Image(systemName: section.symbol)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 46, height: 46)
                                .background(section.color, in: RoundedRectangle(cornerRadius: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(section.title)
                                    .font(.subheadline.weight(.black))
                                    .foregroundStyle(primaryText)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.78)
                                Text(section.subtitle)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(secondaryText)
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 142, alignment: .topLeading)
                        .padding(14)
                        .adminCard(isDarkMode: isDarkMode)
                    }
                    .buttonStyle(AdminPressableButtonStyle())
                    .adminStagger(index: index + 1, isLoaded: isLoaded)
                }
            }
        }
    }

    @ViewBuilder
    private func moreDetailPage(_ section: AdminMoreSection) -> some View {
        if section == .pay {
            paymentsSectionPage
        } else if section == .schedule {
            scheduleSectionPage
        } else if section == .support {
            supportSectionPage
        } else if section == .agents {
            agentsSectionPage
        } else {
            VStack(alignment: .leading, spacing: 16) {
            Button {
                activeMoreSection = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("More")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(section.color)
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                Image(systemName: section.symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(section.color, in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 4) {
                    Text(section.title)
                        .font(.title3.weight(.black))
                        .foregroundStyle(primaryText)
                    Text(section.subtitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }
            }
            .padding(16)
            .adminCard(isDarkMode: isDarkMode)

            ForEach(Array(section.actions.enumerated()), id: \.offset) { index, action in
                Button {
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: action.symbol)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(section.color)
                            .frame(width: 40, height: 40)
                            .background(section.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(action.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(primaryText)
                            Text(action.detail)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(tertiaryText)
                    }
                    .padding(14)
                    .adminCard(isDarkMode: isDarkMode)
                }
                .buttonStyle(AdminPressableButtonStyle())
                .adminStagger(index: index, isLoaded: true)
            }
        }
        }
    }

    private var agentsSectionPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                activeMoreSection = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("More")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AdminPalette.green)
            }
            .buttonStyle(.plain)

            agentsHeader
                .adminStagger(index: 0, isLoaded: true)
            agentsStats
                .adminStagger(index: 1, isLoaded: true)
            agentsToolbar
                .adminStagger(index: 2, isLoaded: true)
            agentsGrid
                .adminStagger(index: 3, isLoaded: true)
            topPerformingAgents
                .adminStagger(index: 4, isLoaded: true)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: activeAgentCountryFilter)
        .animation(.spring(response: 0.24, dampingFraction: 0.82), value: copiedAgentCode)
    }

    private var agentsHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.2.badge.gearshape.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 4) {
                Text("Agents")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(primaryText)
                Text("Referral partners, commissions, and territory performance")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
    }

    private var agentsStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminAgentStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(stat.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                        Spacer()
                        Image(systemName: stat.symbol)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(stat.color)
                    }
                    Text(stat.value)
                        .font(.system(size: 29, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .frame(maxWidth: .infinity, minHeight: 106, alignment: .topLeading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: true)
            }
        }
    }

    private var agentsToolbar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("All Agents")
                    .font(.title3.weight(.black))
                    .foregroundStyle(primaryText)
                Spacer()
                Button {
                    activeAgentSheet = .add
                } label: {
                    Label("ADD AGENT", systemImage: "plus")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(AdminPalette.green, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            Picker("Country", selection: $activeAgentCountryFilter) {
                ForEach(AdminAgentCountryFilter.allCases) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
            .background(cardBackground, in: Capsule())
            .overlay(Capsule().stroke(borderColor, lineWidth: 1))
        }
        .padding(14)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var agentsGrid: some View {
        VStack(spacing: 14) {
            if filteredAgents.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(tertiaryText)
                    Text("No agents found")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text("Try a different country filter.")
                        .font(.subheadline)
                        .foregroundStyle(secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .adminCard(isDarkMode: isDarkMode)
            } else {
                ForEach(Array(filteredAgents.enumerated()), id: \.element.id) { index, agent in
                    agentCard(agent)
                        .adminStagger(index: index, isLoaded: true)
                }
            }
        }
    }

    private func agentCard(_ agent: AdminAgent) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Text(agent.initials)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 58, height: 58)
                    .background(AdminPalette.green, in: Circle())

                VStack(alignment: .leading, spacing: 6) {
                    Text(agent.name)
                        .font(.headline.weight(.black))
                        .foregroundStyle(primaryText)
                    statusBadge(agent.status, foreground: agent.statusColor, background: agent.statusColor.opacity(0.13))
                    Label(agent.location, systemImage: "location.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .lineLimit(2)
                    Text("Joined \(agent.joined)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(tertiaryText)
                }

                Spacer()

                Button {
                    activeAgentSheet = .actions(agent)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(tertiaryText)
                        .frame(width: 34, height: 34)
                        .background(rowBackground, in: RoundedRectangle(cornerRadius: 11))
                }
                .buttonStyle(AdminPressableButtonStyle())
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("REFERRAL CODE")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(secondaryText)

                HStack {
                    Text(agent.referralCode)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(primaryText)
                    Spacer()
                    Button {
                        copyAgentCode(agent.referralCode)
                    } label: {
                        Label(copiedAgentCode == agent.referralCode ? "COPIED" : "COPY", systemImage: "doc.on.doc.fill")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AdminPalette.blue)
                    }
                    .buttonStyle(AdminPressableButtonStyle())
                }
            }
            .padding(13)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))

            HStack(spacing: 9) {
                agentMetric("Students", "\(agent.students)", primaryText)
                agentMetric("Revenue", agent.revenue, AdminPalette.green)
                agentMetric("Commission", agent.commission, AdminPalette.blue)
            }

            HStack(spacing: 9) {
                agentActionButton("VIEW", symbol: "eye.fill", color: AdminPalette.blue) {
                    activeAgentSheet = .view(agent)
                }
                agentActionButton("EDIT", symbol: "pencil", color: AdminPalette.green) {
                    activeAgentSheet = .edit(agent)
                }
                Button {
                    activeAgentSheet = .actions(agent)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.caption.weight(.black))
                        .foregroundStyle(secondaryText)
                        .frame(width: 46, height: 38)
                        .background(Color.clear, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderColor, lineWidth: 1))
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func agentMetric(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.62)
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 68)
        .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))
    }

    private func agentActionButton(_ title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(color, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    @ViewBuilder
    private func agentSheet(_ sheet: AdminAgentSheet) -> some View {
        switch sheet {
        case .add:
            AdminAgentFormSheet(title: "Add Agent", submitTitle: "Create Agent", agent: nil) { agent in
                agents.insert(agent.withID(nextAgentID), at: 0)
                activeAgentSheet = nil
            }
        case .view(let agent):
            agentDetailsSheet(agent)
        case .edit(let agent):
            AdminAgentFormSheet(title: "Edit Agent", submitTitle: "Save Changes", agent: agent) { updatedAgent in
                updateAgent(updatedAgent)
                activeAgentSheet = nil
            }
        case .actions(let agent):
            agentActionsSheet(agent)
        }
    }

    private func agentDetailsSheet(_ agent: AdminAgent) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: agent.name, subtitle: agent.location, symbol: "person.2.badge.gearshape.fill", color: AdminPalette.green)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        Text(agent.initials)
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(AdminPalette.green, in: Circle())

                        VStack(alignment: .leading, spacing: 7) {
                            statusBadge(agent.status, foreground: agent.statusColor, background: agent.statusColor.opacity(0.13))
                            detailRow(symbol: "calendar", text: "Joined \(agent.joined)")
                            detailRow(symbol: "location.fill", text: agent.country.title)
                        }
                    }

                    HStack(spacing: 9) {
                        agentMetric("Students", "\(agent.students)", primaryText)
                        agentMetric("Revenue", agent.revenue, AdminPalette.green)
                        agentMetric("Commission", agent.commission, AdminPalette.blue)
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        Text("Referral Code")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(secondaryText)
                        HStack {
                            Text(agent.referralCode)
                                .font(.headline.weight(.black))
                                .foregroundStyle(primaryText)
                            Spacer()
                            Button {
                                copyAgentCode(agent.referralCode)
                            } label: {
                                Label(copiedAgentCode == agent.referralCode ? "COPIED" : "COPY", systemImage: "doc.on.doc.fill")
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(AdminPalette.blue)
                            }
                            .buttonStyle(AdminPressableButtonStyle())
                        }
                    }
                    .padding(14)
                    .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                HStack(spacing: 10) {
                    agentSheetButton("Edit", symbol: "pencil", color: AdminPalette.green) {
                        activeAgentSheet = .edit(agent)
                    }
                    agentSheetButton("Actions", symbol: "ellipsis", color: AdminPalette.blue) {
                        activeAgentSheet = .actions(agent)
                    }
                }
            }
            .padding(18)
        }
        .background(background)
    }

    private func agentActionsSheet(_ agent: AdminAgent) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: "Agent Actions", subtitle: agent.name, symbol: "ellipsis.circle.fill", color: AdminPalette.green)

            VStack(spacing: 10) {
                agentOptionButton("View Details", detail: "Open full agent profile", symbol: "eye.fill", color: AdminPalette.blue) {
                    activeAgentSheet = .view(agent)
                }
                agentOptionButton("Edit Agent", detail: "Update location, status, code, and metrics", symbol: "pencil", color: AdminPalette.green) {
                    activeAgentSheet = .edit(agent)
                }
                agentOptionButton("Copy Referral Code", detail: agent.referralCode, symbol: "doc.on.doc.fill", color: AdminPalette.blueSoft) {
                    copyAgentCode(agent.referralCode)
                }
                agentOptionButton(agent.status == "ACTIVE" ? "Deactivate Agent" : "Activate Agent", detail: "Change current agent status", symbol: "checkmark.seal.fill", color: AdminPalette.amber) {
                    updateAgent(agent.withStatus(agent.status == "ACTIVE" ? "INACTIVE" : "ACTIVE"))
                    activeAgentSheet = nil
                }
            }
        }
        .padding(18)
        .background(background)
    }

    private func agentOptionButton(_ title: String, detail: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(color)
                    .frame(width: 42, height: 42)
                    .background(color.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text(detail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .lineLimit(2)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.black))
                    .foregroundStyle(tertiaryText)
            }
            .padding(13)
            .adminCard(isDarkMode: isDarkMode)
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private func agentSheetButton(_ title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(color, in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var topPerformingAgents: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Top Performing Agents This Month")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            ForEach(Array(AdminTopAgent.sampleData.enumerated()), id: \.element.id) { index, agent in
                HStack(alignment: .top, spacing: 12) {
                    Text("#\(agent.rank)")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(rankColor(agent.rank), in: Circle())

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            Text(agent.initials)
                                .font(.caption.weight(.black))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(AdminPalette.green, in: Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(agent.name)
                                    .font(.subheadline.weight(.black))
                                    .foregroundStyle(primaryText)
                                Text(agent.territory)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(secondaryText)
                            }
                        }

                        HStack(spacing: 8) {
                            topAgentMetric("New", "\(agent.newStudents)")
                            topAgentMetric("Revenue", agent.revenue, color: AdminPalette.green)
                            topAgentMetric("Commission", agent.commission, color: AdminPalette.blue)
                        }
                    }
                }
                .padding(14)
                .background(rowBackground, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(borderColor, lineWidth: 1))
                .adminStagger(index: index, isLoaded: true)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func topAgentMetric(_ label: String, _ value: String, color: Color? = nil) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(secondaryText)
            Text(value)
                .font(.caption.weight(.black))
                .foregroundStyle(color ?? primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.66)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1:
            return AdminPalette.orange
        case 2:
            return AdminPalette.purpleSoft
        case 3:
            return Color(red: 0.61, green: 0.34, blue: 0.12)
        default:
            return tertiaryText
        }
    }

    private func copyAgentCode(_ code: String) {
        UIPasteboard.general.string = code
        copiedAgentCode = code
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            if copiedAgentCode == code {
                copiedAgentCode = nil
            }
        }
    }

    private var nextAgentID: Int {
        (agents.map(\.id).max() ?? 0) + 1
    }

    private func updateAgent(_ agent: AdminAgent) {
        guard let index = agents.firstIndex(where: { $0.id == agent.id }) else { return }
        agents[index] = agent
    }

    private var paymentsSectionPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                activeMoreSection = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("More")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AdminPalette.amber)
            }
            .buttonStyle(.plain)

            paymentsHeader
                .adminStagger(index: 0, isLoaded: true)
            paymentStats
                .adminStagger(index: 1, isLoaded: true)
            paymentAlert
                .adminStagger(index: 2, isLoaded: true)
            paymentFilters
                .adminStagger(index: 3, isLoaded: true)
            paymentsList
                .adminStagger(index: 4, isLoaded: true)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: activePaymentFilter)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: payments)
    }

    private var paymentsHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "creditcard.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(AdminPalette.amber, in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 4) {
                Text("Payments")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(primaryText)
                Text("Receipts, approvals, and payment status")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(secondaryText)
            }

            Spacer()
        }
    }

    @ViewBuilder
    private func paymentSheet(_ sheet: AdminPaymentSheet) -> some View {
        switch sheet {
        case .receipt(let payment):
            paymentReceiptSheet(payment)
        case .approve(let payment):
            paymentDecisionSheet(
                payment,
                title: "Approve Payment",
                subtitle: "Confirm this receipt and mark the student as paid.",
                symbol: "checkmark.circle.fill",
                color: AdminPalette.green,
                actionTitle: "Approve Payment"
            ) {
                updatePayment(payment.withStatus("PAID"))
                activePaymentSheet = nil
            }
        case .reject(let payment):
            paymentDecisionSheet(
                payment,
                title: "Reject Payment",
                subtitle: "Flag this payment for follow-up with the student.",
                symbol: "xmark.circle.fill",
                color: AdminPalette.red,
                actionTitle: "Reject Payment"
            ) {
                updatePayment(payment.withStatus("FLAGGED"))
                activePaymentSheet = nil
            }
        case .details(let payment):
            paymentDetailsSheet(payment)
        }
    }

    private func paymentReceiptSheet(_ payment: AdminPayment) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: "Payment Receipt", subtitle: payment.student, symbol: "doc.text.viewfinder", color: AdminPalette.blue)

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(payment.amount)
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(primaryText)
                        Spacer()
                        statusBadge(payment.status, foreground: payment.statusForeground, background: payment.statusBackground)
                    }

                    detailRow(symbol: "person.fill", text: payment.student)
                    detailRow(symbol: "book.closed.fill", text: payment.course)
                    detailRow(symbol: "creditcard.fill", text: payment.method)
                    detailRow(symbol: "calendar", text: payment.date)
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Uploaded Receipt")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                    RoundedRectangle(cornerRadius: 18)
                        .fill(rowBackground)
                        .frame(height: 180)
                        .overlay {
                            VStack(spacing: 10) {
                                Image(systemName: "doc.richtext.fill")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundStyle(AdminPalette.blue)
                                Text("Receipt preview")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(primaryText)
                                Text("Manual payment proof for \(payment.amount)")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(secondaryText)
                            }
                        }
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                if payment.status == "PENDING" {
                    HStack(spacing: 10) {
                        paymentSheetButton("Approve", symbol: "checkmark.circle.fill", color: AdminPalette.green) {
                            updatePayment(payment.withStatus("PAID"))
                            activePaymentSheet = nil
                        }
                        paymentSheetButton("Reject", symbol: "xmark.circle.fill", color: AdminPalette.red) {
                            updatePayment(payment.withStatus("FLAGGED"))
                            activePaymentSheet = nil
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(background)
    }

    private func paymentDetailsSheet(_ payment: AdminPayment) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: "Payment Details", subtitle: payment.student, symbol: "creditcard.fill", color: AdminPalette.blue)

                VStack(alignment: .leading, spacing: 12) {
                    paymentInfoRow("Student", payment.student)
                    paymentInfoRow("Course", payment.course)
                    paymentInfoRow("Amount", payment.amount)
                    paymentInfoRow("Method", payment.method)
                    paymentInfoRow("Date", payment.date)
                    HStack {
                        Text("Status")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(secondaryText)
                        Spacer()
                        statusBadge(payment.status, foreground: payment.statusForeground, background: payment.statusBackground)
                    }
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
            }
            .padding(18)
        }
        .background(background)
    }

    private func paymentDecisionSheet(
        _ payment: AdminPayment,
        title: String,
        subtitle: String,
        symbol: String,
        color: Color,
        actionTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: title, subtitle: payment.student, symbol: symbol, color: color)

            Text(subtitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 12) {
                paymentInfoRow("Amount", payment.amount)
                paymentInfoRow("Course", payment.course)
                paymentInfoRow("Method", payment.method)
                paymentInfoRow("Date", payment.date)
            }
            .padding(16)
            .adminCard(isDarkMode: isDarkMode)

            Button(action: action) {
                Label(actionTitle, systemImage: symbol)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(color, in: Capsule())
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(18)
        .background(background)
    }

    private func paymentInfoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
            Spacer(minLength: 12)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(primaryText)
                .multilineTextAlignment(.trailing)
        }
    }

    private func paymentSheetButton(_ title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(color, in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var scheduleSectionPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                activeMoreSection = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("More")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AdminPalette.blue)
            }
            .buttonStyle(.plain)

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Schedule")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                    Text("Week of April 16 - April 22, 2026")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }

                Spacer()

                Button {
                    activeScheduleSheet = .addClass
                } label: {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background(
                            LinearGradient(colors: [AdminPalette.blueSoft, AdminPalette.blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: Circle()
                        )
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
            .adminStagger(index: 0, isLoaded: true)

            scheduleStats
                .adminStagger(index: 1, isLoaded: true)
            scheduleTools
                .adminStagger(index: 2, isLoaded: true)
            weeklyCalendar
                .adminStagger(index: 3, isLoaded: true)
            upcomingSessions
                .adminStagger(index: 4, isLoaded: true)
            if isScheduleConflictsVisible {
                scheduleConflicts
                    .adminStagger(index: 5, isLoaded: true)
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: scheduleDateFilter)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: isScheduleConflictsVisible)
    }

    @ViewBuilder
    private func scheduleSheet(_ sheet: AdminScheduleSheet) -> some View {
        switch sheet {
        case .addClass:
            AdminScheduleClassSheet { session, block in
                scheduleSessions.insert(session, at: 0)
                scheduleBlocks.append(block)
                activeScheduleSheet = nil
            }
        case .resolveConflict(let conflict):
            scheduleResolveConflictSheet(conflict)
        }
    }

    private var scheduleTools: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Filter by Date")
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AdminScheduleDateFilter.allCases) { filter in
                        Button {
                            scheduleDateFilter = filter
                        } label: {
                            Text(filter.title)
                                .font(.caption.weight(.black))
                                .foregroundStyle(scheduleDateFilter == filter ? .white : secondaryText)
                                .padding(.horizontal, 13)
                                .frame(height: 36)
                                .background(scheduleDateFilter == filter ? AdminPalette.blue : cardBackground, in: Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(scheduleDateFilter == filter ? Color.clear : borderColor, lineWidth: 1)
                                )
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }
                }
                .padding(.vertical, 1)
            }

            HStack(spacing: 10) {
                Button {
                    activeScheduleSheet = .addClass
                } label: {
                    Label("ADD CLASS", systemImage: "plus")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(AdminPalette.blue, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())

                Button {
                    isScheduleConflictsVisible.toggle()
                } label: {
                    Label("CONFLICTS", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(AdminPalette.red, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var scheduleConflicts: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Scheduling Conflicts")
                    .font(.title3.weight(.black))
                    .foregroundStyle(primaryText)
                Spacer()
                Text("\(AdminScheduleConflict.sampleData.count)")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(AdminPalette.red, in: Capsule())
            }

            ForEach(AdminScheduleConflict.sampleData) { conflict in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(AdminPalette.red)
                            .frame(width: 34, height: 34)
                            .background(AdminPalette.red.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(conflict.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(primaryText)
                            Text(conflict.time)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(secondaryText)
                        }
                        Spacer()
                    }

                    Text(conflict.detail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        activeScheduleSheet = .resolveConflict(conflict)
                    } label: {
                        Text("RESOLVE")
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .background(AdminPalette.red, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(AdminPressableButtonStyle())
                }
                .padding(14)
                .background(rowBackground, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func scheduleResolveConflictSheet(_ conflict: AdminScheduleConflict) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: "Resolve Conflict", subtitle: conflict.title, symbol: "exclamationmark.triangle.fill", color: AdminPalette.red)

            Text(conflict.detail)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                scheduleResolveOption("Move second class to 5:30 PM", symbol: "clock.arrow.circlepath")
                scheduleResolveOption("Assign alternate teacher", symbol: "person.crop.circle.badge.plus")
                scheduleResolveOption("Open another classroom", symbol: "rectangle.3.group.fill")
            }

            Button {
                activeScheduleSheet = nil
                isScheduleConflictsVisible = false
            } label: {
                Label("Apply Resolution", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(AdminPalette.green, in: Capsule())
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(18)
        .background(background)
    }

    private func scheduleResolveOption(_ title: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(AdminPalette.blue)
                .frame(width: 40, height: 40)
                .background(AdminPalette.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(primaryText)
            Spacer()
            Image(systemName: "circle")
                .font(.caption.weight(.bold))
                .foregroundStyle(tertiaryText)
        }
        .padding(12)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(borderColor, lineWidth: 1))
    }

    private var scheduleStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminScheduleStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        Text(stat.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Image(systemName: stat.symbol)
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(stat.color.opacity(0.85))
                    }

                    Text(stat.value)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                }
                .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: true)
            }
        }
    }

    private var upcomingSessions: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Upcoming Sessions")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            ForEach(Array(filteredScheduleSessions.enumerated()), id: \.element.id) { index, session in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(session.date)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(primaryText)
                            Text(session.time)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(secondaryText)
                        }

                        Spacer()

                        Button {
                        } label: {
                            Label("JOIN", systemImage: "play.fill")
                                .font(.caption.weight(.black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(
                                    LinearGradient(colors: [AdminPalette.greenSoft, AdminPalette.green], startPoint: .topLeading, endPoint: .bottomTrailing),
                                    in: Capsule()
                                )
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }

                    Text(session.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(primaryText)

                    HStack(spacing: 8) {
                        Image(systemName: "link")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(session.fallbackName == nil ? tertiaryText : AdminPalette.green)
                        if let fallbackName = session.fallbackName {
                            Text("Fallback:")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(secondaryText)
                            Text(fallbackName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AdminPalette.blue)
                            Spacer()
                            Text("Edit")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(secondaryText)
                        } else {
                            Text(session.actionTitle ?? "Add fallback meeting link")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(secondaryText)
                            Spacer()
                        }
                    }
                }
                .padding(14)
                .background(rowBackground, in: RoundedRectangle(cornerRadius: 16))
                .adminStagger(index: index, isLoaded: true)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var weeklyCalendar: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Calendar")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    weeklyCalendarHeader

                    ForEach(AdminScheduleHour.sampleData, id: \.self) { hour in
                        weeklyCalendarRow(hour: hour)
                    }
                }
                .padding(.bottom, 4)
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var weeklyCalendarHeader: some View {
        HStack(spacing: 0) {
            Color.clear
                .frame(width: 72, height: 38)

            ForEach(AdminScheduleDay.sampleData) { day in
                Text(day.title)
                    .font(.caption.weight(.black))
                    .foregroundStyle(primaryText)
                    .frame(width: 82, height: 38)
            }
        }
    }

    private func weeklyCalendarRow(hour: Int) -> some View {
        HStack(spacing: 0) {
            Text(scheduleHourLabel(hour))
                .font(.caption2.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 72, height: 76, alignment: .trailing)
                .padding(.trailing, 8)

            ForEach(AdminScheduleDay.sampleData) { day in
                weeklyCalendarCell(day: day, hour: hour)
            }
        }
    }

    private func weeklyCalendarCell(day: AdminScheduleDay, hour: Int) -> some View {
        ZStack {
            Rectangle()
                .fill(Color.clear)
                .frame(width: 82, height: 76)
                .overlay(
                    Rectangle()
                        .stroke(borderColor, lineWidth: 0.7)
                )

            if let block = scheduleBlock(day: day.index, hour: hour) {
                weeklyCalendarBlock(block)
            }
        }
    }

    private func weeklyCalendarBlock(_ block: AdminScheduleBlock) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(block.title)
                .font(.caption2.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(block.batch)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.90))
                .lineLimit(1)
        }
        .frame(width: 70, alignment: .center)
        .frame(minHeight: min(CGFloat(116), block.duration * CGFloat(70)), alignment: .center)
        .padding(6)
        .background(block.color, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: block.color.opacity(0.25), radius: 8, x: 0, y: 5)
        .transition(.scale.combined(with: .opacity))
    }

    private func scheduleBlock(day: Int, hour: Int) -> AdminScheduleBlock? {
        filteredScheduleBlocks.first { block in
            block.day == day && block.startHour == hour
        }
    }

    private func scheduleHourLabel(_ hour: Int) -> String {
        if hour == 12 {
            return "12:00 PM"
        }
        if hour > 12 {
            return "\(hour - 12):00 PM"
        }
        return "\(hour):00 AM"
    }

    private var supportSectionPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                activeMoreSection = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("More")
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AdminPalette.redSoft)
            }
            .buttonStyle(.plain)

            supportHeader
                .adminStagger(index: 0, isLoaded: true)
            supportStats
                .adminStagger(index: 1, isLoaded: true)
            supportUrgentAlert
                .adminStagger(index: 2, isLoaded: true)
            supportFilters
                .adminStagger(index: 3, isLoaded: true)
            supportTicketsList
                .adminStagger(index: 4, isLoaded: true)
            supportAnalytics
                .adminStagger(index: 5, isLoaded: true)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: activeSupportFilter)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: activeSupportCategory)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: supportTickets)
    }

    private var supportHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "questionmark.bubble.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(AdminPalette.redSoft, in: RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 4) {
                Text("Support")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(primaryText)
                Text("Tickets, help desk, and issue resolution")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(secondaryText)
            }

            Spacer()
        }
    }

    @ViewBuilder
    private func supportSheet(_ sheet: AdminSupportSheet) -> some View {
        switch sheet {
        case .urgentTickets:
            supportUrgentTicketsSheet
        case .details(let ticket):
            supportTicketDetailsSheet(ticket)
        case .start(let ticket):
            supportDecisionSheet(
                ticket,
                title: "Start Working",
                subtitle: "Assign this ticket and move it into active progress.",
                symbol: "arrow.up.right.circle.fill",
                color: AdminPalette.amber,
                actionTitle: "Start Working"
            ) {
                updateSupportTicket(ticket.withStatus("IN PROGRESS", assigned: "Support Team"))
                activeSupportSheet = nil
            }
        case .resolve(let ticket):
            supportDecisionSheet(
                ticket,
                title: "Mark Resolved",
                subtitle: "Close this ticket after confirming the issue is resolved.",
                symbol: "checkmark.circle.fill",
                color: AdminPalette.green,
                actionTitle: "Mark Resolved"
            ) {
                updateSupportTicket(ticket.withStatus("RESOLVED", assigned: ticket.assigned))
                activeSupportSheet = nil
            }
        case .reassign(let ticket):
            supportReassignSheet(ticket)
        }
    }

    private var supportUrgentTicketsSheet: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                sheetHeader(title: "Urgent Tickets", subtitle: "8 tickets need attention", symbol: "exclamationmark.circle.fill", color: AdminPalette.red)

                ForEach(supportTickets.filter { $0.priority == "URGENT" }) { ticket in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(ticket.id)
                                .font(.caption.weight(.black))
                                .foregroundStyle(primaryText)
                            Spacer()
                            statusBadge(ticket.status, foreground: ticket.statusForeground, background: ticket.statusBackground)
                        }
                        Text(ticket.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text(ticket.description)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            activeSupportSheet = .details(ticket)
                        } label: {
                            Text("VIEW DETAILS")
                                .font(.caption.weight(.black))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(AdminPalette.blue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }
                    .padding(14)
                    .adminCard(isDarkMode: isDarkMode)
                }
            }
            .padding(18)
        }
        .background(background)
    }

    private func supportTicketDetailsSheet(_ ticket: AdminSupportTicket) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                sheetHeader(title: ticket.id, subtitle: ticket.name, symbol: "ticket.fill", color: AdminPalette.blue)

                VStack(alignment: .leading, spacing: 12) {
                    Text(ticket.description)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    detailRow(symbol: "tag.fill", text: ticket.category)
                    detailRow(symbol: "flag.fill", text: ticket.priority)
                    detailRow(symbol: "clock.fill", text: ticket.time)
                    detailRow(symbol: "person.fill", text: "Assigned to: \(ticket.assigned)")
                    HStack(spacing: 8) {
                        statusBadge(ticket.status, foreground: ticket.statusForeground, background: ticket.statusBackground)
                        statusBadge(ticket.category, foreground: ticket.categoryColor, background: ticket.categoryColor.opacity(0.13))
                    }
                }
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)

                HStack(spacing: 10) {
                    if ticket.status == "OPEN" {
                        supportSheetButton("Start", symbol: "arrow.up.right.circle.fill", color: AdminPalette.amber) {
                            activeSupportSheet = .start(ticket)
                        }
                    } else {
                        supportSheetButton("Resolve", symbol: "checkmark.circle.fill", color: AdminPalette.green) {
                            activeSupportSheet = .resolve(ticket)
                        }
                    }
                    supportSheetButton("Reassign", symbol: "person.2.fill", color: AdminPalette.blue) {
                        activeSupportSheet = .reassign(ticket)
                    }
                }
            }
            .padding(18)
        }
        .background(background)
    }

    private func supportDecisionSheet(
        _ ticket: AdminSupportTicket,
        title: String,
        subtitle: String,
        symbol: String,
        color: Color,
        actionTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: title, subtitle: ticket.id, symbol: symbol, color: color)

            Text(subtitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 10) {
                paymentInfoRow("Student", ticket.name)
                paymentInfoRow("Category", ticket.category)
                paymentInfoRow("Priority", ticket.priority)
                paymentInfoRow("Current status", ticket.status)
            }
            .padding(16)
            .adminCard(isDarkMode: isDarkMode)

            Button(action: action) {
                Label(actionTitle, systemImage: symbol)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(color, in: Capsule())
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(18)
        .background(background)
    }

    private func supportReassignSheet(_ ticket: AdminSupportTicket) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetHeader(title: "Reassign Ticket", subtitle: ticket.id, symbol: "person.2.fill", color: AdminPalette.blue)

            VStack(spacing: 10) {
                supportAssignOption("Payment Team", detail: "Best for payment and receipt issues", ticket: ticket)
                supportAssignOption("IT Team", detail: "Best for class access and technical issues", ticket: ticket)
                supportAssignOption("Academic Support", detail: "Best for homework and teacher help", ticket: ticket)
            }
        }
        .padding(18)
        .background(background)
    }

    private func supportAssignOption(_ team: String, detail: String, ticket: AdminSupportTicket) -> some View {
        Button {
            updateSupportTicket(ticket.withStatus(ticket.status, assigned: team))
            activeSupportSheet = nil
        } label: {
            HStack(spacing: 12) {
                Text(String(team.prefix(1)))
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(AdminPalette.green, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(team)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text(detail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tertiaryText)
            }
            .padding(12)
            .adminCard(isDarkMode: isDarkMode)
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private func supportSheetButton(_ title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(color, in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var supportStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminSupportStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(stat.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                        Spacer()
                        Image(systemName: stat.symbol)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(stat.color)
                    }
                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                }
                .frame(maxWidth: .infinity, minHeight: 108, alignment: .topLeading)
                .padding(16)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: true)
            }
        }
    }

    private var supportUrgentAlert: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AdminPalette.red)

            VStack(alignment: .leading, spacing: 10) {
                Text("8 Urgent Tickets Require Immediate Attention")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(primaryText)
                Text("Critical issues including payment problems and class access issues need urgent resolution.")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    activeSupportSheet = .urgentTickets
                } label: {
                    Label("VIEW URGENT TICKETS", systemImage: "exclamationmark.circle.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 38)
                        .background(AdminPalette.red, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())

                Text("Last urgent ticket: 5 minutes ago")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AdminPalette.red)
            }
        }
        .padding(16)
        .background(AdminPalette.red.opacity(isDarkMode ? 0.18 : 0.10), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AdminPalette.red.opacity(0.55), lineWidth: 1.5))
    }

    private var supportFilters: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AdminSupportFilter.allCases) { filter in
                        Button {
                            activeSupportFilter = filter
                        } label: {
                            Text(filter.title)
                                .font(.caption.weight(.black))
                                .foregroundStyle(activeSupportFilter == filter ? .white : secondaryText)
                                .padding(.horizontal, 13)
                                .frame(height: 36)
                                .background(activeSupportFilter == filter ? filter.color : cardBackground, in: Capsule())
                                .overlay(Capsule().stroke(activeSupportFilter == filter ? Color.clear : borderColor, lineWidth: 1))
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }
                }
                .padding(.vertical, 1)
            }

            Picker("Category", selection: $activeSupportCategory) {
                ForEach(AdminSupportCategory.allCases) { category in
                    Text(category.title).tag(category)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
            .background(cardBackground, in: Capsule())
            .overlay(Capsule().stroke(borderColor, lineWidth: 1))
        }
        .padding(14)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var supportTicketsList: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Tickets")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            if filteredSupportTickets.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(tertiaryText)
                    Text("No tickets found")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text("Try a different status or category.")
                        .font(.subheadline)
                        .foregroundStyle(secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .adminCard(isDarkMode: isDarkMode)
            } else {
                ForEach(Array(filteredSupportTickets.enumerated()), id: \.element.id) { index, ticket in
                    supportTicketCard(ticket)
                        .adminStagger(index: index, isLoaded: true)
                }
            }
        }
    }

    private func supportTicketCard(_ ticket: AdminSupportTicket) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Text(ticket.avatar)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(AdminPalette.blue, in: Circle())

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(ticket.id)
                            .font(.caption.weight(.black))
                            .foregroundStyle(primaryText)
                        Text(ticket.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                    }
                    Text(ticket.description)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                statusBadge(ticket.status, foreground: ticket.statusForeground, background: ticket.statusBackground)
            }

            HStack(spacing: 7) {
                statusBadge(ticket.category, foreground: ticket.categoryColor, background: ticket.categoryColor.opacity(0.13))
                statusBadge(ticket.priority, foreground: ticket.priorityColor, background: ticket.priorityColor.opacity(0.13))
                Label(ticket.time, systemImage: "clock.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(tertiaryText)
            }

            Text("Assigned to: \(ticket.assigned)")
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)

            HStack(spacing: 9) {
                supportActionButton("VIEW", symbol: "eye.fill", color: AdminPalette.blue) {
                    activeSupportSheet = .details(ticket)
                }
                if ticket.status == "OPEN" {
                    supportActionButton("START", symbol: "arrow.up.right.circle.fill", color: AdminPalette.amber) {
                        activeSupportSheet = .start(ticket)
                    }
                } else {
                    supportActionButton("RESOLVE", symbol: "checkmark.circle.fill", color: AdminPalette.green) {
                        activeSupportSheet = .resolve(ticket)
                    }
                }
                supportActionButton("REASSIGN", symbol: "person.2.fill", color: secondaryText, filled: false) {
                    activeSupportSheet = .reassign(ticket)
                }
            }
        }
        .padding(15)
        .padding(.leading, 4)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 18))
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(ticket.borderColor)
                .frame(width: 4)
        }
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(borderColor, lineWidth: 1))
    }

    private func supportActionButton(_ title: String, symbol: String, color: Color, filled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption2.weight(.black))
                .foregroundStyle(filled ? .white : color)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(filled ? color : Color.clear, in: Capsule())
                .overlay(Capsule().stroke(filled ? Color.clear : borderColor, lineWidth: 1))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private var supportAnalytics: some View {
        VStack(spacing: 14) {
            supportCategoryDistribution
            supportTopTeams
        }
    }

    private var supportCategoryDistribution: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ticket Distribution by Category")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            ForEach(AdminSupportCategoryMetric.sampleData) { metric in
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(metric.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Spacer()
                        Text("\(metric.count) tickets")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(secondaryText)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(rowBackground)
                            Capsule()
                                .fill(metric.color)
                                .frame(width: proxy.size.width * min(CGFloat(metric.count) / 100, 1))
                        }
                    }
                    .frame(height: 10)
                }
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private var supportTopTeams: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Top Support Team Members")
                .font(.title3.weight(.black))
                .foregroundStyle(primaryText)

            ForEach(AdminSupportTeamMember.sampleData) { member in
                HStack(spacing: 12) {
                    Text(member.avatar)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background(member.color, in: Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(member.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text("\(member.resolved) resolved - Avg \(member.avgTime)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(AdminPalette.amber)
                        Text(String(format: "%.1f", member.rating))
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(primaryText)
                    }
                }
                .padding(14)
                .background(member.highlight ? AdminPalette.green.opacity(0.08) : rowBackground, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(member.highlight ? AdminPalette.green : Color.clear, lineWidth: 1.5))
            }
        }
        .padding(16)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func updateSupportTicket(_ ticket: AdminSupportTicket) {
        guard let index = supportTickets.firstIndex(where: { $0.id == ticket.id }) else { return }
        supportTickets[index] = ticket
    }

    private var paymentStats: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(Array(AdminPaymentStat.sampleData.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        Image(systemName: stat.symbol)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(stat.color)
                            .frame(width: 40, height: 40)
                            .background(stat.color.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))

                        Spacer()

                        if let trend = stat.trend {
                            HStack(spacing: 3) {
                                Image(systemName: "arrow.up.right")
                                Text(trend)
                            }
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AdminPalette.green)
                        }
                    }

                    Text(stat.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(secondaryText)
                    Text(stat.value)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                    if let subtitle = stat.subtitle {
                        Text(subtitle)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(stat.color)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 154, alignment: .topLeading)
                .padding(14)
                .adminCard(isDarkMode: isDarkMode)
                .adminStagger(index: index, isLoaded: true)
            }
        }
    }

    private var paymentAlert: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AdminPalette.amber)
                .frame(width: 34)

            VStack(alignment: .leading, spacing: 9) {
                Text("23 Manual Payments Awaiting Approval")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(primaryText)
                Text("Students have submitted payment receipts that require admin verification before classroom assignment.")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    activePaymentFilter = .pending
                } label: {
                    Label("REVIEW PENDING PAYMENTS", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(AdminPalette.amber, in: Capsule())
                }
                .buttonStyle(AdminPressableButtonStyle())
            }
        }
        .padding(16)
        .background(AdminPalette.amber.opacity(isDarkMode ? 0.18 : 0.12), in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AdminPalette.amber)
                .frame(width: 4)
        }
    }

    private var paymentFilters: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AdminPaymentFilter.allCases) { filter in
                        Button {
                            activePaymentFilter = filter
                        } label: {
                            Text(filter.displayTitle)
                                .font(.caption.weight(.black))
                                .foregroundStyle(activePaymentFilter == filter ? .white : secondaryText)
                                .padding(.horizontal, 13)
                                .frame(height: 36)
                                .background(activePaymentFilter == filter ? filter.activeColor : cardBackground, in: Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(activePaymentFilter == filter ? Color.clear : borderColor, lineWidth: 1)
                                )
                        }
                        .buttonStyle(AdminPressableButtonStyle())
                    }
                }
                .padding(.vertical, 1)
            }

            Button {
            } label: {
                Label("EXPORT REPORT", systemImage: "square.and.arrow.down.fill")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AdminPalette.blue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(AdminPalette.blue.opacity(0.08), in: Capsule())
                    .overlay(Capsule().stroke(AdminPalette.blue.opacity(0.18), lineWidth: 1))
            }
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(14)
        .adminCard(isDarkMode: isDarkMode)
    }

    @ViewBuilder
    private var paymentsList: some View {
        if filteredPayments.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "creditcard.trianglebadge.exclamationmark")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(tertiaryText)
                Text("No payments found")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(primaryText)
                Text("Try a different payment filter.")
                    .font(.subheadline)
                    .foregroundStyle(secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .adminCard(isDarkMode: isDarkMode)
        } else {
            VStack(spacing: 12) {
                ForEach(Array(filteredPayments.enumerated()), id: \.element.id) { index, payment in
                    paymentCard(payment)
                        .adminStagger(index: index, isLoaded: true)
                }
            }
        }
    }

    private func paymentCard(_ payment: AdminPayment) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top, spacing: 12) {
                Text(payment.initials)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(AdminPalette.blue, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text(payment.student)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text(payment.course)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(secondaryText)
                    Text("\(payment.method) - \(payment.date)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(tertiaryText)
                }

                Spacer()

                statusBadge(payment.status, foreground: payment.statusForeground, background: payment.statusBackground)
            }

            HStack {
                Text(payment.amount)
                    .font(.title3.weight(.black))
                    .foregroundStyle(primaryText)
                Spacer()
            }
            .padding(12)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 14))

            if payment.status == "PENDING" {
                VStack(spacing: 9) {
                    HStack(spacing: 9) {
                        paymentActionButton("RECEIPT", symbol: "eye.fill", color: AdminPalette.blue) {
                            activePaymentSheet = .receipt(payment)
                        }
                        paymentActionButton("APPROVE", symbol: "checkmark.circle.fill", color: AdminPalette.green) {
                            activePaymentSheet = .approve(payment)
                        }
                    }
                    paymentActionButton("REJECT", symbol: "xmark.circle.fill", color: AdminPalette.red) {
                        activePaymentSheet = .reject(payment)
                    }
                }
            } else {
                paymentActionButton("VIEW DETAILS", symbol: "eye.fill", color: AdminPalette.blue) {
                    activePaymentSheet = .details(payment)
                }
            }
        }
        .padding(14)
        .adminCard(isDarkMode: isDarkMode)
    }

    private func paymentActionButton(_ title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(color, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(AdminPressableButtonStyle())
    }

    private func updatePayment(_ payment: AdminPayment) {
        guard let index = payments.firstIndex(where: { $0.id == payment.id }) else { return }
        payments[index] = payment
    }

    private func listPage(title: String, subtitle: String, symbol: String, color: Color, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(color, in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(secondaryText)
                }
            }
            .adminStagger(index: 0, isLoaded: isLoaded)

            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(color)
                    Text(item)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(primaryText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tertiaryText)
                }
                .padding(15)
                .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(borderColor, lineWidth: 1)
                )
                .adminStagger(index: index + 1, isLoaded: isLoaded)
            }
        }
        .animation(.spring(response: 0.44, dampingFraction: 0.88), value: isLoaded)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.headline.weight(.bold))
            .foregroundStyle(primaryText)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(AdminDashboardTab.allCases) { tab in
                Button {
                    guard activeTab != tab else { return }

                    withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                        activeTab = tab
                        isLoaded = false
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                            isLoaded = true
                        }
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: activeTab == tab ? tab.activeSymbol : tab.symbol)
                            .font(.system(size: 18, weight: .bold))
                            .frame(height: 20)
                        Text(tab.shortTitle)
                            .font(.system(size: 10, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(activeTab == tab ? AdminPalette.blue : secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background {
                        if activeTab == tab {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AdminPalette.blue.opacity(isDarkMode ? 0.20 : 0.10))
                                .matchedGeometryEffect(id: "admin-tab", in: tabNamespace)
                        }
                    }
                    .scaleEffect(activeTab == tab ? 1.02 : 1)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(borderColor)
                .frame(height: 1)
        }
    }

    private var primaryText: Color {
        isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14)
    }

    private var secondaryText: Color {
        isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48)
    }

    private var tertiaryText: Color {
        isDarkMode ? .white.opacity(0.44) : Color(red: 0.55, green: 0.58, blue: 0.65)
    }

    private var cardBackground: Color {
        isDarkMode ? Color.white.opacity(0.08) : .white
    }

    private var rowBackground: Color {
        isDarkMode ? Color.white.opacity(0.06) : Color(red: 0.97, green: 0.98, blue: 1.0)
    }

    private var borderColor: Color {
        isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94)
    }
}

private enum AdminDashboardTab: String, CaseIterable, Identifiable {
    case dashboard
    case students
    case teachers
    case courses
    case payments

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .students: return "Students"
        case .teachers: return "Teachers"
        case .courses: return "Courses"
        case .payments: return "More"
        }
    }

    var shortTitle: String {
        switch self {
        case .dashboard: return "Home"
        case .students: return "Students"
        case .teachers: return "Teachers"
        case .courses: return "Courses"
        case .payments: return "More"
        }
    }

    var symbol: String {
        switch self {
        case .dashboard: return "square.grid.2x2"
        case .students: return "person.3"
        case .teachers: return "person.badge.key"
        case .courses: return "book.closed"
        case .payments: return "ellipsis.circle"
        }
    }

    var activeSymbol: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .students: return "person.3.fill"
        case .teachers: return "person.badge.key.fill"
        case .courses: return "book.closed.fill"
        case .payments: return "ellipsis.circle.fill"
        }
    }
}

private enum AdminMoreSection: String, CaseIterable, Identifiable {
    case pay
    case schedule
    case support
    case agents
    case institutions
    case reports
    case security
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pay: return "Pay"
        case .schedule: return "Schedule"
        case .support: return "Support"
        case .agents: return "Agents"
        case .institutions: return "Institutions"
        case .reports: return "Reports"
        case .security: return "Security"
        case .profile: return "Profile"
        }
    }

    var subtitle: String {
        switch self {
        case .pay: return "Payments, receipts, approvals"
        case .schedule: return "Classes, batches, calendars"
        case .support: return "Tickets, help desk, issues"
        case .agents: return "Referral agents and commissions"
        case .institutions: return "Branches and organization"
        case .reports: return "Analytics and exports"
        case .security: return "Access and account safety"
        case .profile: return "Admin account settings"
        }
    }

    var symbol: String {
        switch self {
        case .pay: return "creditcard.fill"
        case .schedule: return "calendar"
        case .support: return "questionmark.bubble.fill"
        case .agents: return "person.2.badge.gearshape.fill"
        case .institutions: return "building.2.fill"
        case .reports: return "chart.bar.xaxis"
        case .security: return "lock.shield.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .pay: return AdminPalette.amber
        case .schedule: return AdminPalette.blue
        case .support: return AdminPalette.redSoft
        case .agents: return AdminPalette.green
        case .institutions: return AdminPalette.purple
        case .reports: return AdminPalette.blueSoft
        case .security: return AdminPalette.red
        case .profile: return AdminPalette.greenSoft
        }
    }

    var actions: [AdminMoreAction] {
        switch self {
        case .pay:
            return [
                AdminMoreAction(title: "Pending Approvals", detail: "23 payments need review", symbol: "clock.fill"),
                AdminMoreAction(title: "Manual Receipts", detail: "Verify uploaded bank receipts", symbol: "doc.text.fill"),
                AdminMoreAction(title: "Revenue Summary", detail: "ETB 428K this month", symbol: "chart.line.uptrend.xyaxis")
            ]
        case .schedule:
            return [
                AdminMoreAction(title: "Class Calendar", detail: "Review weekly batches and live sessions", symbol: "calendar"),
                AdminMoreAction(title: "Tutor Sessions", detail: "Manage one-on-one bookings", symbol: "person.2.fill"),
                AdminMoreAction(title: "Conflicts", detail: "Check overlapping room and teacher schedules", symbol: "exclamationmark.triangle.fill")
            ]
        case .support:
            return [
                AdminMoreAction(title: "Open Tickets", detail: "15 support tickets are active", symbol: "tray.full.fill"),
                AdminMoreAction(title: "Urgent Issues", detail: "8 tickets need immediate response", symbol: "exclamationmark.triangle.fill"),
                AdminMoreAction(title: "Knowledge Base", detail: "Manage help topics and saved replies", symbol: "book.pages.fill")
            ]
        case .agents:
            return [
                AdminMoreAction(title: "Agent Roster", detail: "Review regional referral partners", symbol: "person.2.fill"),
                AdminMoreAction(title: "Referral Codes", detail: "Copy and manage agent enrollment codes", symbol: "doc.on.doc.fill"),
                AdminMoreAction(title: "Commissions", detail: "Track generated revenue and payouts", symbol: "banknote.fill")
            ]
        case .institutions:
            return [
                AdminMoreAction(title: "Institution Profile", detail: "Wallin academy organization details", symbol: "building.columns.fill"),
                AdminMoreAction(title: "Branches", detail: "Manage online and physical campuses", symbol: "map.fill"),
                AdminMoreAction(title: "Departments", detail: "Connect courses, teachers, and support teams", symbol: "square.grid.2x2.fill")
            ]
        case .reports:
            return [
                AdminMoreAction(title: "Enrollment Report", detail: "Track new, active, and inactive students", symbol: "person.3.fill"),
                AdminMoreAction(title: "Finance Report", detail: "Export revenue and unpaid balances", symbol: "dollarsign.circle.fill"),
                AdminMoreAction(title: "Performance Report", detail: "Course, teacher, and classroom analytics", symbol: "chart.bar.fill")
            ]
        case .security:
            return [
                AdminMoreAction(title: "Admin Roles", detail: "Review permissions and role access", symbol: "person.badge.key.fill"),
                AdminMoreAction(title: "Two-Factor Login", detail: "Require stronger sign-in verification", symbol: "lock.rotation"),
                AdminMoreAction(title: "Audit Log", detail: "View recent sensitive account activity", symbol: "list.bullet.rectangle.fill")
            ]
        case .profile:
            return [
                AdminMoreAction(title: "Admin Sarah", detail: "Edit profile, email, and contact details", symbol: "person.fill"),
                AdminMoreAction(title: "Notification Settings", detail: "Choose payment and ticket alerts", symbol: "bell.fill"),
                AdminMoreAction(title: "Sign Out", detail: "End the current admin session", symbol: "rectangle.portrait.and.arrow.right")
            ]
        }
    }
}

private struct AdminMoreAction {
    let title: String
    let detail: String
    let symbol: String
}

private enum AdminAgentCountryFilter: String, CaseIterable, Identifiable {
    case all
    case ethiopia
    case nigeria
    case kenya
    case ghana

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All Countries"
        case .ethiopia: return "Ethiopia"
        case .nigeria: return "Nigeria"
        case .kenya: return "Kenya"
        case .ghana: return "Ghana"
        }
    }
}

private enum AdminAgentSheet: Identifiable {
    case add
    case view(AdminAgent)
    case edit(AdminAgent)
    case actions(AdminAgent)

    var id: String {
        switch self {
        case .add:
            return "agent-add"
        case .view(let agent):
            return "agent-view-\(agent.id)"
        case .edit(let agent):
            return "agent-edit-\(agent.id)"
        case .actions(let agent):
            return "agent-actions-\(agent.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .add, .edit:
            return [.large]
        case .view:
            return [.medium, .large]
        case .actions:
            return [.height(440), .medium]
        }
    }
}

private struct AdminAgentStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
    let color: Color

    static let sampleData = [
        AdminAgentStat(label: "Total Agents", value: "8", symbol: "person.2.fill", color: AdminPalette.blue),
        AdminAgentStat(label: "Active Agents", value: "7", symbol: "checkmark.seal.fill", color: AdminPalette.green),
        AdminAgentStat(label: "Students Recruited", value: "324", symbol: "person.3.fill", color: AdminPalette.blueSoft),
        AdminAgentStat(label: "Total Commissions", value: "ETB 48.6K", symbol: "banknote.fill", color: AdminPalette.green)
    ]
}

private struct AdminAgent: Identifiable {
    let id: Int
    let name: String
    let initials: String
    let status: String
    let location: String
    let country: AdminAgentCountryFilter
    let joined: String
    let referralCode: String
    let students: Int
    let revenue: String
    let commission: String

    var statusColor: Color {
        status == "ACTIVE" ? AdminPalette.green : Color(red: 0.50, green: 0.54, blue: 0.62)
    }

    func withID(_ id: Int) -> AdminAgent {
        AdminAgent(
            id: id,
            name: name,
            initials: initials,
            status: status,
            location: location,
            country: country,
            joined: joined,
            referralCode: referralCode,
            students: students,
            revenue: revenue,
            commission: commission
        )
    }

    func withStatus(_ status: String) -> AdminAgent {
        AdminAgent(
            id: id,
            name: name,
            initials: initials,
            status: status,
            location: location,
            country: country,
            joined: joined,
            referralCode: referralCode,
            students: students,
            revenue: revenue,
            commission: commission
        )
    }

    static let sampleData = [
        AdminAgent(id: 1, name: "Mohamed Ali", initials: "MA", status: "ACTIVE", location: "Addis Ababa, Ethiopia", country: .ethiopia, joined: "Jan 2026", referralCode: "ET-AA-001", students: 87, revenue: "ETB 104.4K", commission: "ETB 15.7K"),
        AdminAgent(id: 2, name: "Fatima Hassan", initials: "FH", status: "ACTIVE", location: "Dire Dawa, Ethiopia", country: .ethiopia, joined: "Feb 2026", referralCode: "ET-DD-002", students: 64, revenue: "ETB 76.8K", commission: "ETB 11.5K"),
        AdminAgent(id: 3, name: "John Okonkwo", initials: "JO", status: "ACTIVE", location: "Lagos, Nigeria", country: .nigeria, joined: "Jan 2026", referralCode: "NG-LA-003", students: 52, revenue: "ETB 62.4K", commission: "ETB 9.4K"),
        AdminAgent(id: 4, name: "Grace Mwangi", initials: "GM", status: "ACTIVE", location: "Nairobi, Kenya", country: .kenya, joined: "Mar 2026", referralCode: "KE-NB-004", students: 48, revenue: "ETB 57.6K", commission: "ETB 8.6K"),
        AdminAgent(id: 5, name: "Kwame Asante", initials: "KA", status: "ACTIVE", location: "Accra, Ghana", country: .ghana, joined: "Feb 2026", referralCode: "GH-AC-005", students: 38, revenue: "ETB 45.6K", commission: "ETB 6.8K"),
        AdminAgent(id: 6, name: "Aisha Yusuf", initials: "AY", status: "INACTIVE", location: "Bahir Dar, Ethiopia", country: .ethiopia, joined: "Dec 2025", referralCode: "ET-BD-006", students: 35, revenue: "ETB 42.0K", commission: "ETB 6.3K")
    ]
}

private struct AdminTopAgent: Identifiable {
    let id = UUID()
    let rank: Int
    let name: String
    let initials: String
    let territory: String
    let newStudents: Int
    let revenue: String
    let commission: String

    static let sampleData = [
        AdminTopAgent(rank: 1, name: "Mohamed Ali", initials: "MA", territory: "Addis Ababa, Ethiopia", newStudents: 24, revenue: "ETB 28,800", commission: "ETB 4,320"),
        AdminTopAgent(rank: 2, name: "Fatima Hassan", initials: "FH", territory: "Dire Dawa, Ethiopia", newStudents: 18, revenue: "ETB 21,600", commission: "ETB 3,240"),
        AdminTopAgent(rank: 3, name: "John Okonkwo", initials: "JO", territory: "Lagos, Nigeria", newStudents: 15, revenue: "ETB 18,000", commission: "ETB 2,700")
    ]
}

private enum AdminSupportFilter: String, CaseIterable, Identifiable {
    case open
    case inProgress
    case resolved
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .open: return "OPEN (15)"
        case .inProgress: return "IN PROGRESS (28)"
        case .resolved: return "RESOLVED (204)"
        case .all: return "ALL"
        }
    }

    var color: Color {
        switch self {
        case .open: return AdminPalette.red
        case .inProgress: return AdminPalette.amber
        case .resolved: return AdminPalette.green
        case .all: return AdminPalette.blue
        }
    }
}

private enum AdminSupportCategory: String, CaseIterable, Identifiable {
    case all
    case payment
    case technical
    case academic
    case scheduling

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All Categories"
        case .payment: return "Payment"
        case .technical: return "Technical"
        case .academic: return "Academic"
        case .scheduling: return "Scheduling"
        }
    }

    var ticketValue: String {
        switch self {
        case .all: return ""
        case .payment: return "PAYMENT"
        case .technical: return "TECHNICAL"
        case .academic: return "ACADEMIC"
        case .scheduling: return "SCHEDULING"
        }
    }
}

private enum AdminSupportSheet: Identifiable {
    case urgentTickets
    case details(AdminSupportTicket)
    case start(AdminSupportTicket)
    case reassign(AdminSupportTicket)
    case resolve(AdminSupportTicket)

    var id: String {
        switch self {
        case .urgentTickets:
            return "support-urgent"
        case .details(let ticket):
            return "support-details-\(ticket.id)"
        case .start(let ticket):
            return "support-start-\(ticket.id)"
        case .reassign(let ticket):
            return "support-reassign-\(ticket.id)"
        case .resolve(let ticket):
            return "support-resolve-\(ticket.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .urgentTickets, .details:
            return [.medium, .large]
        case .start, .resolve:
            return [.height(410), .medium]
        case .reassign:
            return [.height(430), .medium]
        }
    }
}

private struct AdminSupportStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
    let color: Color

    static let sampleData = [
        AdminSupportStat(label: "Total Tickets", value: "247", symbol: "list.bullet.rectangle.fill", color: Color(red: 0.36, green: 0.40, blue: 0.48)),
        AdminSupportStat(label: "Open Tickets", value: "15", symbol: "circle.fill", color: AdminPalette.red),
        AdminSupportStat(label: "In Progress", value: "28", symbol: "clock.fill", color: AdminPalette.amber),
        AdminSupportStat(label: "Avg Response Time", value: "2.4h", symbol: "timer", color: AdminPalette.green)
    ]
}

private struct AdminSupportTicket: Identifiable, Equatable {
    let id: String
    let name: String
    let avatar: String
    let description: String
    let category: String
    let priority: String
    let time: String
    let status: String
    let assigned: String

    var categoryColor: Color {
        switch category {
        case "PAYMENT": return AdminPalette.green
        case "TECHNICAL": return AdminPalette.red
        case "ACADEMIC": return AdminPalette.blue
        case "SCHEDULING": return AdminPalette.amber
        case "TEACHER": return AdminPalette.purple
        default: return Color.gray
        }
    }

    var priorityColor: Color {
        priority == "URGENT" ? AdminPalette.red : Color(red: 0.50, green: 0.54, blue: 0.62)
    }

    var statusForeground: Color {
        switch status {
        case "OPEN": return AdminPalette.red
        case "IN PROGRESS": return AdminPalette.amber
        case "RESOLVED": return AdminPalette.green
        default: return Color.gray
        }
    }

    var statusBackground: Color {
        statusForeground.opacity(0.13)
    }

    var borderColor: Color {
        status == "OPEN" ? AdminPalette.red : AdminPalette.blue
    }

    func withStatus(_ status: String, assigned: String) -> AdminSupportTicket {
        AdminSupportTicket(
            id: id,
            name: name,
            avatar: avatar,
            description: description,
            category: category,
            priority: priority,
            time: time,
            status: status,
            assigned: assigned
        )
    }

    static let sampleData = [
        AdminSupportTicket(id: "#TKT-1247", name: "Abebe Kebede", avatar: "AK", description: "Payment submitted but not reflected in account", category: "PAYMENT", priority: "URGENT", time: "5 min ago", status: "OPEN", assigned: "Unassigned"),
        AdminSupportTicket(id: "#TKT-1246", name: "Tigist Alemu", avatar: "TA", description: "Cannot access live class - Join button not working", category: "TECHNICAL", priority: "URGENT", time: "12 min ago", status: "IN PROGRESS", assigned: "IT Team"),
        AdminSupportTicket(id: "#TKT-1245", name: "Dawit Tesfaye", avatar: "DT", description: "Need help understanding homework assignment", category: "ACADEMIC", priority: "NORMAL", time: "28 min ago", status: "IN PROGRESS", assigned: "Academic Support"),
        AdminSupportTicket(id: "#TKT-1244", name: "Marta Girma", avatar: "MG", description: "Class time conflict with work schedule", category: "SCHEDULING", priority: "NORMAL", time: "1 hour ago", status: "OPEN", assigned: "Unassigned")
    ]
}

private struct AdminSupportCategoryMetric: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
    let color: Color

    static let sampleData = [
        AdminSupportCategoryMetric(name: "Payment Issues", count: 87, color: AdminPalette.green),
        AdminSupportCategoryMetric(name: "Technical Problems", count: 62, color: AdminPalette.red),
        AdminSupportCategoryMetric(name: "Academic Support", count: 48, color: AdminPalette.blue),
        AdminSupportCategoryMetric(name: "Scheduling Issues", count: 32, color: AdminPalette.amber),
        AdminSupportCategoryMetric(name: "Teacher Concerns", count: 18, color: AdminPalette.purple)
    ]
}

private struct AdminSupportTeamMember: Identifiable {
    let id = UUID()
    let name: String
    let avatar: String
    let resolved: Int
    let avgTime: String
    let rating: Double
    let color: Color
    let highlight: Bool

    static let sampleData = [
        AdminSupportTeamMember(name: "Payment Team", avatar: "P", resolved: 156, avgTime: "1.8h", rating: 4.9, color: AdminPalette.green, highlight: false),
        AdminSupportTeamMember(name: "IT Team", avatar: "I", resolved: 142, avgTime: "2.1h", rating: 4.8, color: AdminPalette.green, highlight: false),
        AdminSupportTeamMember(name: "Academic Support", avatar: "A", resolved: 128, avgTime: "2.5h", rating: 4.7, color: AdminPalette.green, highlight: true)
    ]
}

private enum AdminPaymentFilter: String, CaseIterable, Identifiable {
    case pending
    case flagged
    case paid
    case overdue
    case refunds
    case all

    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .pending: return "PENDING (23)"
        case .flagged: return "FLAGGED (7)"
        case .paid: return "PAID (682)"
        case .overdue: return "OVERDUE (34)"
        case .refunds: return "REFUNDS (5)"
        case .all: return "ALL"
        }
    }

    var activeColor: Color {
        switch self {
        case .pending: return AdminPalette.amber
        case .flagged: return AdminPalette.red
        case .paid: return AdminPalette.green
        case .overdue: return AdminPalette.red
        case .refunds: return AdminPalette.purple
        case .all: return AdminPalette.blue
        }
    }
}

private enum AdminPaymentSheet: Identifiable {
    case receipt(AdminPayment)
    case approve(AdminPayment)
    case reject(AdminPayment)
    case details(AdminPayment)

    var id: String {
        switch self {
        case .receipt(let payment):
            return "payment-receipt-\(payment.id)"
        case .approve(let payment):
            return "payment-approve-\(payment.id)"
        case .reject(let payment):
            return "payment-reject-\(payment.id)"
        case .details(let payment):
            return "payment-details-\(payment.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .receipt:
            return [.large]
        case .approve, .reject:
            return [.height(390), .medium]
        case .details:
            return [.medium, .large]
        }
    }
}

private struct AdminPaymentStat: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let subtitle: String?
    let trend: String?
    let symbol: String
    let color: Color

    static let sampleData = [
        AdminPaymentStat(title: "Monthly Revenue", value: "ETB 428K", subtitle: nil, trend: "+18%", symbol: "dollarsign.circle.fill", color: AdminPalette.green),
        AdminPaymentStat(title: "Pending Approvals", value: "23", subtitle: "ETB 27,600 total value", trend: nil, symbol: "clock.fill", color: AdminPalette.amber),
        AdminPaymentStat(title: "Paid This Month", value: "682", subtitle: "ETB 817,200 collected", trend: nil, symbol: "checkmark.circle.fill", color: AdminPalette.green),
        AdminPaymentStat(title: "Overdue Payments", value: "34", subtitle: "ETB 40,800 overdue", trend: nil, symbol: "exclamationmark.circle.fill", color: AdminPalette.red)
    ]
}

private struct AdminPayment: Identifiable, Equatable {
    let id: Int
    let student: String
    let initials: String
    let course: String
    let amount: String
    let method: String
    let date: String
    let status: String

    var statusForeground: Color {
        switch status {
        case "PENDING":
            return Color(red: 0.72, green: 0.39, blue: 0.04)
        case "PAID":
            return Color(red: 0.05, green: 0.45, blue: 0.24)
        case "OVERDUE", "FLAGGED":
            return Color(red: 0.72, green: 0.12, blue: 0.14)
        case "REFUND":
            return AdminPalette.purple
        default:
            return Color(red: 0.50, green: 0.54, blue: 0.62)
        }
    }

    var statusBackground: Color {
        switch status {
        case "PENDING":
            return AdminPalette.amber.opacity(0.14)
        case "PAID":
            return AdminPalette.green.opacity(0.14)
        case "OVERDUE", "FLAGGED":
            return AdminPalette.red.opacity(0.14)
        case "REFUND":
            return AdminPalette.purple.opacity(0.14)
        default:
            return Color(red: 0.88, green: 0.91, blue: 0.95)
        }
    }

    func withStatus(_ status: String) -> AdminPayment {
        AdminPayment(
            id: id,
            student: student,
            initials: initials,
            course: course,
            amount: amount,
            method: method,
            date: date,
            status: status
        )
    }

    static let sampleData = [
        AdminPayment(id: 1, student: "Abebe Kebede", initials: "AK", course: "English Level 1A", amount: "ETB 1200", method: "Manual", date: "Apr 11, 2026", status: "PENDING"),
        AdminPayment(id: 2, student: "Tigist Alemu", initials: "TA", course: "Math Level 2B", amount: "ETB 1500", method: "Manual", date: "Apr 11, 2026", status: "PENDING"),
        AdminPayment(id: 3, student: "Dawit Tesfaye", initials: "DT", course: "English Level 2C", amount: "ETB 1200", method: "Stripe", date: "Apr 10, 2026", status: "PAID"),
        AdminPayment(id: 4, student: "Marta Girma", initials: "MG", course: "Math Level 1A", amount: "ETB 1500", method: "Telebirr", date: "Apr 10, 2026", status: "PAID")
    ]
}

private struct AdminScheduleStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
    let color: Color

    static let sampleData = [
        AdminScheduleStat(label: "Classes This Week", value: "9", symbol: "book.closed.fill", color: Color(red: 0.36, green: 0.40, blue: 0.48)),
        AdminScheduleStat(label: "Teaching Hours", value: "18", symbol: "clock.fill", color: AdminPalette.blue),
        AdminScheduleStat(label: "Today's Classes", value: "3", symbol: "person.3.fill", color: AdminPalette.amber),
        AdminScheduleStat(label: "Scheduling Conflicts", value: "0", symbol: "bolt.fill", color: AdminPalette.green)
    ]
}

private enum AdminScheduleDateFilter: String, CaseIterable, Identifiable, Hashable {
    case all
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .monday: return "Mon, Apr 17"
        case .tuesday: return "Tue, Apr 18"
        case .wednesday: return "Wed, Apr 19"
        case .thursday: return "Thu, Apr 20"
        case .friday: return "Fri, Apr 21"
        }
    }

    var dateTitle: String {
        switch self {
        case .all: return ""
        case .monday: return "Monday, Apr 17"
        case .tuesday: return "Tuesday, Apr 18"
        case .wednesday: return "Wednesday, Apr 19"
        case .thursday: return "Thursday, Apr 20"
        case .friday: return "Friday, Apr 21"
        }
    }

    var dayIndex: Int {
        switch self {
        case .all: return -1
        case .monday: return 0
        case .tuesday: return 1
        case .wednesday: return 2
        case .thursday: return 3
        case .friday: return 4
        }
    }
}

private enum AdminScheduleSheet: Identifiable {
    case addClass
    case resolveConflict(AdminScheduleConflict)

    var id: String {
        switch self {
        case .addClass:
            return "schedule-add-class"
        case .resolveConflict(let conflict):
            return "schedule-resolve-\(conflict.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .addClass:
            return [.large]
        case .resolveConflict:
            return [.height(520), .large]
        }
    }
}

private struct AdminScheduleSession: Identifiable {
    let id: Int
    let date: String
    let time: String
    let title: String
    let fallbackName: String?
    let actionTitle: String?

    static let sampleData = [
        AdminScheduleSession(id: 1, date: "Monday, Apr 17", time: "10:00 AM - 11:30 AM", title: "English Level 1A - Batch 1", fallbackName: "Zoom", actionTitle: nil),
        AdminScheduleSession(id: 2, date: "Monday, Apr 17", time: "4:00 PM - 5:30 PM", title: "English Level 1C - Batch 2", fallbackName: nil, actionTitle: "Add fallback meeting link"),
        AdminScheduleSession(id: 3, date: "Tuesday, Apr 18", time: "2:00 PM - 3:30 PM", title: "Math Level 2B - Batch 3", fallbackName: "Google Meet", actionTitle: nil),
        AdminScheduleSession(id: 4, date: "Wednesday, Apr 19", time: "10:00 AM - 11:30 AM", title: "English Level 1A - Batch 1", fallbackName: "Zoom", actionTitle: nil),
        AdminScheduleSession(id: 5, date: "Wednesday, Apr 19", time: "4:00 PM - 5:30 PM", title: "English Level 1C - Batch 2", fallbackName: nil, actionTitle: "Add fallback meeting link")
    ]
}

private struct AdminScheduleConflict: Identifiable {
    let id: Int
    let title: String
    let time: String
    let detail: String

    static let sampleData = [
        AdminScheduleConflict(id: 1, title: "Teacher overlap", time: "Monday, Apr 17 - 4:00 PM", detail: "Sarah Johnson is assigned to English Level 1C while also covering a support tutorial."),
        AdminScheduleConflict(id: 2, title: "Classroom capacity", time: "Tuesday, Apr 18 - 2:00 PM", detail: "Math Level 2B Batch 3 exceeds the recommended classroom capacity by 6 students.")
    ]
}

private struct AdminScheduleDay: Identifiable {
    let id = UUID()
    let index: Int
    let title: String

    static let sampleData = [
        AdminScheduleDay(index: 0, title: "Mon"),
        AdminScheduleDay(index: 1, title: "Tue"),
        AdminScheduleDay(index: 2, title: "Wed"),
        AdminScheduleDay(index: 3, title: "Thu"),
        AdminScheduleDay(index: 4, title: "Fri")
    ]
}

private enum AdminScheduleHour {
    static let sampleData = Array(7...21)
}

private struct AdminScheduleBlock: Identifiable {
    let id: Int
    let title: String
    let batch: String
    let day: Int
    let startHour: Int
    let duration: CGFloat
    let color: Color

    static let sampleData = [
        AdminScheduleBlock(id: 1, title: "English 1A", batch: "Batch 1", day: 0, startHour: 10, duration: 1.5, color: AdminPalette.blue),
        AdminScheduleBlock(id: 2, title: "English 1A", batch: "Batch 1", day: 2, startHour: 10, duration: 1.5, color: AdminPalette.blueDeep),
        AdminScheduleBlock(id: 3, title: "Math 2B", batch: "Batch 3", day: 1, startHour: 14, duration: 1.5, color: AdminPalette.purple),
        AdminScheduleBlock(id: 4, title: "English 1C", batch: "Batch 2", day: 0, startHour: 16, duration: 1.5, color: AdminPalette.blue),
        AdminScheduleBlock(id: 5, title: "English 1C", batch: "Batch 2", day: 2, startHour: 16, duration: 1.5, color: AdminPalette.blueDeep)
    ]
}

private enum AdminStudentFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case inactive
    case unpaid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "ALL STUDENTS"
        case .active: return "ACTIVE"
        case .inactive: return "INACTIVE"
        case .unpaid: return "UNPAID"
        }
    }
}

private enum AdminStudentSheet: Identifiable {
    case add
    case view(AdminStudent)
    case edit(AdminStudent)
    case more(AdminStudent)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .view(let student):
            return "view-\(student.id)"
        case .edit(let student):
            return "edit-\(student.id)"
        case .more(let student):
            return "more-\(student.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .add, .edit:
            return [.large]
        case .view:
            return [.medium, .large]
        case .more:
            return [.height(430), .medium]
        }
    }
}

private enum AdminTeacherSheet: Identifiable {
    case add
    case view(AdminTeacher)
    case edit(AdminTeacher)

    var id: String {
        switch self {
        case .add:
            return "teacher-add"
        case .view(let teacher):
            return "teacher-view-\(teacher.id)"
        case .edit(let teacher):
            return "teacher-edit-\(teacher.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .add, .edit:
            return [.large]
        case .view:
            return [.medium, .large]
        }
    }
}

private enum AdminCourseSheet: Identifiable {
    case create
    case view(AdminCourse)
    case edit(AdminCourse)
    case classrooms(AdminCourse)
    case pricing(AdminCourse)

    var id: String {
        switch self {
        case .create:
            return "course-create"
        case .view(let course):
            return "course-view-\(course.id)"
        case .edit(let course):
            return "course-edit-\(course.id)"
        case .classrooms(let course):
            return "course-classrooms-\(course.id)"
        case .pricing(let course):
            return "course-pricing-\(course.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        switch self {
        case .create, .edit:
            return [.large]
        case .view:
            return [.medium, .large]
        case .classrooms:
            return [.height(500), .large]
        case .pricing:
            return [.height(430), .medium]
        }
    }
}

private struct AdminStudentStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color

    static let sampleData = [
        AdminStudentStat(label: "Total Students", value: "847", color: AdminPalette.blue),
        AdminStudentStat(label: "Active Students", value: "682", color: AdminPalette.green),
        AdminStudentStat(label: "Inactive Students", value: "165", color: AdminPalette.amber),
        AdminStudentStat(label: "Unpaid", value: "34", color: AdminPalette.red)
    ]
}

private struct AdminTeacherStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color

    static let sampleData = [
        AdminTeacherStat(label: "Total Teachers", value: "24", color: AdminPalette.blue),
        AdminTeacherStat(label: "Active Teachers", value: "22", color: AdminPalette.green),
        AdminTeacherStat(label: "Avg Rating", value: "4.7", color: AdminPalette.blue),
        AdminTeacherStat(label: "Total Classes", value: "1,248", color: AdminPalette.purple)
    ]
}

private struct AdminCourseStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color

    static let sampleData = [
        AdminCourseStat(label: "Total Courses", value: "12", color: AdminPalette.blue),
        AdminCourseStat(label: "Active Courses", value: "10", color: AdminPalette.green),
        AdminCourseStat(label: "Total Classrooms", value: "38", color: AdminPalette.blue),
        AdminCourseStat(label: "Total Students", value: "847", color: AdminPalette.purple)
    ]
}

private struct AdminStat: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let symbol: String
    let change: String
    let isPositive: Bool
    let gradient: [Color]
    let background: Color
    let subtitle: String?

    static let sampleData = [
        AdminStat(title: "Total Students", value: "847", symbol: "person.3.fill", change: "+12%", isPositive: true, gradient: [AdminPalette.blueSoft, AdminPalette.blue], background: Color(red: 0.91, green: 0.95, blue: 1.0), subtitle: nil),
        AdminStat(title: "Monthly Revenue", value: "ETB 428K", symbol: "dollarsign.circle.fill", change: "+18%", isPositive: true, gradient: [AdminPalette.greenSoft, AdminPalette.green], background: Color(red: 0.90, green: 0.98, blue: 0.94), subtitle: "ETB 156K this week"),
        AdminStat(title: "Pending Payments", value: "23", symbol: "clock.fill", change: "-5%", isPositive: false, gradient: [AdminPalette.amber, AdminPalette.orange], background: Color(red: 1.0, green: 0.96, blue: 0.87), subtitle: "ETB 27,600 total"),
        AdminStat(title: "Support Tickets", value: "15", symbol: "headphones", change: "+8%", isPositive: true, gradient: [AdminPalette.redSoft, AdminPalette.red], background: Color(red: 1.0, green: 0.92, blue: 0.92), subtitle: "8 urgent, 7 normal")
    ]
}

private struct AdminQuickAction: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let gradient: [Color]

    static let sampleData = [
        AdminQuickAction(title: "ADD STUDENT", subtitle: "Enroll new student", symbol: "plus", gradient: [AdminPalette.blue, AdminPalette.blueDeep]),
        AdminQuickAction(title: "CREATE COURSE", subtitle: "Add new program", symbol: "book.closed.fill", gradient: [AdminPalette.greenSoft, AdminPalette.green]),
        AdminQuickAction(title: "APPROVE PAYMENTS", subtitle: "Review 23 pending", symbol: "checkmark.circle.fill", gradient: [AdminPalette.amber, AdminPalette.orange]),
        AdminQuickAction(title: "VIEW REPORTS", subtitle: "Analytics insights", symbol: "chart.bar.xaxis", gradient: [AdminPalette.purpleSoft, AdminPalette.purple])
    ]
}

private struct AdminActivity: Identifiable {
    let id = UUID()
    let name: String
    let action: String
    let time: String
    let symbol: String
    let color: Color

    static let sampleData = [
        AdminActivity(name: "Abebe Kebede", action: "Completed payment for English Level 1A", time: "5 min ago", symbol: "dollarsign.circle.fill", color: AdminPalette.green),
        AdminActivity(name: "Tigist Alemu", action: "Enrolled in Math Level 2B Batch 3", time: "12 min ago", symbol: "person.3.fill", color: AdminPalette.blue),
        AdminActivity(name: "Dawit Tesfaye", action: "Opened support ticket for a payment issue", time: "28 min ago", symbol: "headphones", color: AdminPalette.amber),
        AdminActivity(name: "Marta Girma", action: "Submitted manual payment receipt", time: "45 min ago", symbol: "creditcard.fill", color: AdminPalette.green),
        AdminActivity(name: "Teacher John", action: "Uploaded materials for English 1A", time: "1 hour ago", symbol: "doc.text.fill", color: AdminPalette.purple)
    ]
}

private struct AdminClassroom: Identifiable {
    let id = UUID()
    let name: String
    let students: Int
    let total: Int
    let color: Color

    var progress: CGFloat {
        CGFloat(students) / CGFloat(total)
    }

    static let sampleData = [
        AdminClassroom(name: "English 1A", students: 28, total: 30, color: AdminPalette.amber),
        AdminClassroom(name: "Math 2B", students: 25, total: 30, color: AdminPalette.green),
        AdminClassroom(name: "English 2C", students: 18, total: 25, color: AdminPalette.green),
        AdminClassroom(name: "Math 1A", students: 30, total: 30, color: AdminPalette.red)
    ]
}

private struct AdminTeacher: Identifiable {
    let id: Int
    let name: String
    let subject: String
    let avatar: String
    let status: String
    let students: Int
    let classes: Int
    let rating: Double

    var statusForeground: Color {
        status == "ACTIVE" ? AdminPalette.green : Color(red: 0.50, green: 0.54, blue: 0.62)
    }

    var statusBackground: Color {
        status == "ACTIVE" ? AdminPalette.green.opacity(0.14) : Color(red: 0.88, green: 0.91, blue: 0.95)
    }

    static func generatedID() -> Int {
        Int.random(in: 100...999)
    }

    static func initials(for name: String) -> String {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()

        return initials.isEmpty ? "TC" : initials
    }

    static let sampleData = [
        AdminTeacher(id: 1, name: "Sarah Johnson", subject: "English", avatar: "SJ", status: "ACTIVE", students: 156, classes: 8, rating: 4.9),
        AdminTeacher(id: 2, name: "Michael Chen", subject: "Mathematics", avatar: "MC", status: "ACTIVE", students: 142, classes: 7, rating: 4.8),
        AdminTeacher(id: 3, name: "Aisha Mohammed", subject: "English", avatar: "AM", status: "ACTIVE", students: 138, classes: 6, rating: 4.7),
        AdminTeacher(id: 4, name: "David Kim", subject: "Mathematics", avatar: "DK", status: "ACTIVE", students: 125, classes: 5, rating: 4.6),
        AdminTeacher(id: 5, name: "Fatima Hassan", subject: "English", avatar: "FH", status: "ACTIVE", students: 118, classes: 6, rating: 4.8),
        AdminTeacher(id: 6, name: "James Wilson", subject: "Mathematics", avatar: "JW", status: "INACTIVE", students: 112, classes: 5, rating: 4.5)
    ]
}

private struct AdminCourse: Identifiable {
    let id: UUID
    let name: String
    let status: AdminCourseStatus
    let type: AdminCourseType
    let levels: Int
    let sections: Int
    let students: Int
    let pricePerMonth: Int
    let revenue: Int

    init(
        id: UUID = UUID(),
        name: String,
        status: AdminCourseStatus,
        type: AdminCourseType,
        levels: Int,
        sections: Int,
        students: Int,
        pricePerMonth: Int,
        revenue: Int
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.type = type
        self.levels = levels
        self.sections = sections
        self.students = students
        self.pricePerMonth = pricePerMonth
        self.revenue = revenue
    }

    func withPricePerMonth(_ pricePerMonth: Int) -> AdminCourse {
        AdminCourse(
            id: id,
            name: name,
            status: status,
            type: type,
            levels: levels,
            sections: sections,
            students: students,
            pricePerMonth: pricePerMonth,
            revenue: pricePerMonth * students
        )
    }

    static let sampleData = [
        AdminCourse(name: "English", status: .active, type: .classBased, levels: 3, sections: 8, students: 428, pricePerMonth: 1200, revenue: 513600),
        AdminCourse(name: "Mathematics", status: .active, type: .classBased, levels: 3, sections: 6, students: 312, pricePerMonth: 1500, revenue: 468000),
        AdminCourse(name: "Science", status: .active, type: .classBased, levels: 2, sections: 4, students: 107, pricePerMonth: 1800, revenue: 192600)
    ]
}

private enum AdminCourseStatus: String, CaseIterable, Identifiable {
    case active
    case inactive

    var id: String { rawValue }

    var title: String {
        rawValue.uppercased()
    }

    var foreground: Color {
        switch self {
        case .active:
            return Color(red: 0.05, green: 0.45, blue: 0.24)
        case .inactive:
            return Color(red: 0.50, green: 0.54, blue: 0.62)
        }
    }

    var background: Color {
        switch self {
        case .active:
            return AdminPalette.green.opacity(0.14)
        case .inactive:
            return Color(red: 0.88, green: 0.91, blue: 0.95)
        }
    }
}

private enum AdminCourseType: String, CaseIterable, Identifiable {
    case classBased
    case tutorialBased

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classBased:
            return "CLASS-BASED"
        case .tutorialBased:
            return "TUTORIAL-BASED"
        }
    }
}

private struct AdminStudent: Identifiable {
    let id: String
    let name: String
    let avatar: String
    let email: String
    let phone: String
    let classroom: String
    let paymentStatus: String
    let status: String

    var paymentForeground: Color {
        switch paymentStatus {
        case "PAID":
            return Color(red: 0.05, green: 0.45, blue: 0.24)
        case "DUE":
            return Color(red: 0.72, green: 0.39, blue: 0.04)
        case "OVERDUE":
            return Color(red: 0.72, green: 0.12, blue: 0.14)
        default:
            return Color(red: 0.32, green: 0.36, blue: 0.44)
        }
    }

    var paymentBackground: Color {
        switch paymentStatus {
        case "PAID":
            return AdminPalette.green.opacity(0.14)
        case "DUE":
            return AdminPalette.amber.opacity(0.16)
        case "OVERDUE":
            return AdminPalette.red.opacity(0.14)
        default:
            return Color(red: 0.88, green: 0.91, blue: 0.95)
        }
    }

    var statusForeground: Color {
        status == "ACTIVE" ? AdminPalette.green : Color(red: 0.55, green: 0.58, blue: 0.65)
    }

    var statusBackground: Color {
        status == "ACTIVE" ? AdminPalette.green.opacity(0.14) : Color(red: 0.88, green: 0.91, blue: 0.95)
    }

    func withPaymentStatus(_ paymentStatus: String) -> AdminStudent {
        AdminStudent(
            id: id,
            name: name,
            avatar: avatar,
            email: email,
            phone: phone,
            classroom: classroom,
            paymentStatus: paymentStatus,
            status: status
        )
    }

    func withStatus(_ status: String) -> AdminStudent {
        AdminStudent(
            id: id,
            name: name,
            avatar: avatar,
            email: email,
            phone: phone,
            classroom: classroom,
            paymentStatus: paymentStatus,
            status: status
        )
    }

    static func generatedID() -> String {
        "STU\(Int.random(in: 1000...9999))"
    }

    static func initials(for name: String) -> String {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()

        return initials.isEmpty ? "ST" : initials
    }

    static let sampleData = [
        AdminStudent(id: "STU0847", name: "Abebe Kebede", avatar: "AK", email: "abebe.k@email.com", phone: "+251 91 234 5678", classroom: "English Level 1A Batch 1", paymentStatus: "PAID", status: "ACTIVE"),
        AdminStudent(id: "STU0846", name: "Tigist Alemu", avatar: "TA", email: "tigist.a@email.com", phone: "+251 92 345 6789", classroom: "Math Level 2B Batch 3", paymentStatus: "PAID", status: "ACTIVE"),
        AdminStudent(id: "STU0845", name: "Dawit Tesfaye", avatar: "DT", email: "dawit.t@email.com", phone: "+251 93 456 7890", classroom: "English Level 2C Batch 2", paymentStatus: "DUE", status: "ACTIVE"),
        AdminStudent(id: "STU0844", name: "Marta Girma", avatar: "MG", email: "marta.g@email.com", phone: "+251 94 567 8901", classroom: "Math Level 1A Batch 1", paymentStatus: "PENDING", status: "INACTIVE"),
        AdminStudent(id: "STU0843", name: "Samuel Haile", avatar: "SH", email: "samuel.h@email.com", phone: "+251 95 678 9012", classroom: "English Level 1B Batch 2", paymentStatus: "PAID", status: "ACTIVE"),
        AdminStudent(id: "STU0842", name: "Rahel Tadesse", avatar: "RT", email: "rahel.t@email.com", phone: "+251 96 789 0123", classroom: "Math Level 2A Batch 1", paymentStatus: "OVERDUE", status: "INACTIVE")
    ]
}

private enum AdminPalette {
    static let blue = Color(red: 0.18, green: 0.39, blue: 0.88)
    static let blueDeep = Color(red: 0.10, green: 0.24, blue: 0.64)
    static let blueSoft = Color(red: 0.36, green: 0.56, blue: 0.98)
    static let green = Color(red: 0.12, green: 0.67, blue: 0.39)
    static let greenSoft = Color(red: 0.28, green: 0.82, blue: 0.55)
    static let amber = Color(red: 0.94, green: 0.58, blue: 0.12)
    static let orange = Color(red: 0.88, green: 0.36, blue: 0.10)
    static let red = Color(red: 0.88, green: 0.20, blue: 0.22)
    static let redSoft = Color(red: 0.98, green: 0.42, blue: 0.42)
    static let purple = Color(red: 0.46, green: 0.28, blue: 0.86)
    static let purpleSoft = Color(red: 0.64, green: 0.45, blue: 0.96)
}

private struct AdminPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

private struct AdminStudentFormSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var name: String
    @State private var email: String
    @State private var phone: String
    @State private var classroom: String
    @State private var paymentStatus: String
    @State private var status: String

    let title: String
    let submitTitle: String
    let student: AdminStudent?
    let onSave: (AdminStudent) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !classroom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(title: String, submitTitle: String, student: AdminStudent?, onSave: @escaping (AdminStudent) -> Void) {
        self.title = title
        self.submitTitle = submitTitle
        self.student = student
        self.onSave = onSave
        _name = State(initialValue: student?.name ?? "")
        _email = State(initialValue: student?.email ?? "")
        _phone = State(initialValue: student?.phone ?? "")
        _classroom = State(initialValue: student?.classroom ?? "")
        _paymentStatus = State(initialValue: student?.paymentStatus ?? "PENDING")
        _status = State(initialValue: student?.status ?? "ACTIVE")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: student == nil ? "person.badge.plus" : "pencil")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AdminPalette.blue, in: RoundedRectangle(cornerRadius: 15))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text(student?.id ?? "New student profile")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }
                }

                VStack(spacing: 12) {
                    formField("Name", text: $name, symbol: "person.fill")
                    formField("Email", text: $email, symbol: "envelope.fill", keyboard: .emailAddress)
                    formField("Phone", text: $phone, symbol: "phone.fill", keyboard: .phonePad)
                    formField("Classroom", text: $classroom, symbol: "book.closed.fill")
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Payment Status")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Payment Status", selection: $paymentStatus) {
                        ForEach(["PAID", "DUE", "PENDING", "OVERDUE"], id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Student Status")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Student Status", selection: $status) {
                        ForEach(["ACTIVE", "INACTIVE"], id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Button {
                    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                    let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
                    let trimmedClassroom = classroom.trimmingCharacters(in: .whitespacesAndNewlines)
                    let savedStudent = AdminStudent(
                        id: student?.id ?? AdminStudent.generatedID(),
                        name: trimmedName,
                        avatar: AdminStudent.initials(for: trimmedName),
                        email: trimmedEmail,
                        phone: trimmedPhone,
                        classroom: trimmedClassroom,
                        paymentStatus: paymentStatus,
                        status: status
                    )
                    onSave(savedStudent)
                } label: {
                    Text(submitTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(canSave ? AdminPalette.blue : Color.gray.opacity(0.55), in: Capsule())
                }
                .disabled(!canSave)
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                    : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private func formField(_ label: String, text: Binding<String>, symbol: String, keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 18)

            TextField(label, text: text)
                .font(.subheadline.weight(.semibold))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress ? .never : .words)
                .autocorrectionDisabled(keyboard == .emailAddress)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

private struct AdminTeacherFormSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var name: String
    @State private var subject: String
    @State private var status: String
    @State private var students: String
    @State private var classes: String
    @State private var rating: String

    let title: String
    let submitTitle: String
    let teacher: AdminTeacher?
    let onSave: (AdminTeacher) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && Int(students) != nil
            && Int(classes) != nil
            && Double(rating) != nil
    }

    init(title: String, submitTitle: String, teacher: AdminTeacher?, onSave: @escaping (AdminTeacher) -> Void) {
        self.title = title
        self.submitTitle = submitTitle
        self.teacher = teacher
        self.onSave = onSave
        _name = State(initialValue: teacher?.name ?? "")
        _subject = State(initialValue: teacher?.subject ?? "")
        _status = State(initialValue: teacher?.status ?? "ACTIVE")
        _students = State(initialValue: teacher.map { "\($0.students)" } ?? "")
        _classes = State(initialValue: teacher.map { "\($0.classes)" } ?? "")
        _rating = State(initialValue: teacher.map { String(format: "%.1f", $0.rating) } ?? "")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: teacher == nil ? "person.badge.plus" : "pencil")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 15))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text(teacher.map { "Teacher #\($0.id)" } ?? "New teacher profile")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }
                }

                VStack(spacing: 12) {
                    formField("Name", text: $name, symbol: "person.fill")
                    formField("Subject", text: $subject, symbol: "book.closed.fill")
                    formField("Students", text: $students, symbol: "person.3.fill", keyboard: .numberPad)
                    formField("Classes", text: $classes, symbol: "rectangle.stack.fill", keyboard: .numberPad)
                    formField("Rating", text: $rating, symbol: "star.fill", keyboard: .decimalPad)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Teacher Status")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Teacher Status", selection: $status) {
                        ForEach(["ACTIVE", "INACTIVE"], id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Button {
                    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    let trimmedSubject = subject.trimmingCharacters(in: .whitespacesAndNewlines)
                    let savedTeacher = AdminTeacher(
                        id: teacher?.id ?? AdminTeacher.generatedID(),
                        name: trimmedName,
                        subject: trimmedSubject,
                        avatar: AdminTeacher.initials(for: trimmedName),
                        status: status,
                        students: Int(students) ?? 0,
                        classes: Int(classes) ?? 0,
                        rating: Double(rating) ?? 0
                    )
                    onSave(savedTeacher)
                } label: {
                    Text(submitTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(canSave ? AdminPalette.green : Color.gray.opacity(0.55), in: Capsule())
                }
                .disabled(!canSave)
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                    : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private func formField(_ label: String, text: Binding<String>, symbol: String, keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 18)

            TextField(label, text: text)
                .font(.subheadline.weight(.semibold))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .words : .never)
                .autocorrectionDisabled(keyboard != .default)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

private struct AdminCourseFormSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var name: String
    @State private var status: AdminCourseStatus
    @State private var type: AdminCourseType
    @State private var levels: String
    @State private var sections: String
    @State private var students: String
    @State private var pricePerMonth: String

    let title: String
    let submitTitle: String
    let course: AdminCourse?
    let onSave: (AdminCourse) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var parsedLevels: Int? { Int(levels) }
    private var parsedSections: Int? { Int(sections) }
    private var parsedStudents: Int? { Int(students) }
    private var parsedPrice: Int? { Int(pricePerMonth) }
    private var projectedRevenue: Int {
        (parsedStudents ?? 0) * (parsedPrice ?? 0)
    }
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && parsedLevels != nil
            && parsedSections != nil
            && parsedStudents != nil
            && parsedPrice != nil
    }

    init(title: String, submitTitle: String, course: AdminCourse?, onSave: @escaping (AdminCourse) -> Void) {
        self.title = title
        self.submitTitle = submitTitle
        self.course = course
        self.onSave = onSave
        _name = State(initialValue: course?.name ?? "")
        _status = State(initialValue: course?.status ?? .active)
        _type = State(initialValue: course?.type ?? .classBased)
        _levels = State(initialValue: course.map { "\($0.levels)" } ?? "")
        _sections = State(initialValue: course.map { "\($0.sections)" } ?? "")
        _students = State(initialValue: course.map { "\($0.students)" } ?? "")
        _pricePerMonth = State(initialValue: course.map { "\($0.pricePerMonth)" } ?? "")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: course == nil ? "book.badge.plus" : "pencil")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 15))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text(course?.name ?? "New course program")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }
                }

                VStack(spacing: 12) {
                    formField("Course Name", text: $name, symbol: "book.closed.fill")
                    formField("Levels", text: $levels, symbol: "square.stack.3d.up.fill", keyboard: .numberPad)
                    formField("Sections", text: $sections, symbol: "rectangle.3.group.fill", keyboard: .numberPad)
                    formField("Students", text: $students, symbol: "person.3.fill", keyboard: .numberPad)
                    formField("Price Per Month", text: $pricePerMonth, symbol: "dollarsign.circle.fill", keyboard: .numberPad)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Course Status")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Course Status", selection: $status) {
                        ForEach(AdminCourseStatus.allCases) { status in
                            Text(status.title).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Course Type")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Course Type", selection: $type) {
                        ForEach(AdminCourseType.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Projected Revenue")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Text("ETB \(projectedRevenue.formatted()) / month")
                        .font(.title3.weight(.black))
                        .foregroundStyle(AdminPalette.green)
                }
                .padding(14)
                .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))

                Button {
                    let savedCourse = AdminCourse(
                        id: course?.id ?? UUID(),
                        name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                        status: status,
                        type: type,
                        levels: parsedLevels ?? 0,
                        sections: parsedSections ?? 0,
                        students: parsedStudents ?? 0,
                        pricePerMonth: parsedPrice ?? 0,
                        revenue: projectedRevenue
                    )
                    onSave(savedCourse)
                } label: {
                    Text(submitTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(canSave ? AdminPalette.green : Color.gray.opacity(0.55), in: Capsule())
                }
                .disabled(!canSave)
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(sheetBackground)
    }

    private var sheetBackground: some View {
        LinearGradient(
            colors: isDarkMode
                ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private func formField(_ label: String, text: Binding<String>, symbol: String, keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 18)

            TextField(label, text: text)
                .font(.subheadline.weight(.semibold))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .words : .never)
                .autocorrectionDisabled(keyboard != .default)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

private struct AdminCoursePricingSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var pricePerMonth: String

    let course: AdminCourse
    let onSave: (AdminCourse) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var parsedPrice: Int? { Int(pricePerMonth) }
    private var projectedRevenue: Int { (parsedPrice ?? 0) * course.students }

    init(course: AdminCourse, onSave: @escaping (AdminCourse) -> Void) {
        self.course = course
        self.onSave = onSave
        _pricePerMonth = State(initialValue: "\(course.pricePerMonth)")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(AdminPalette.amber, in: RoundedRectangle(cornerRadius: 15))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Set Pricing")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(primaryText)
                    Text(course.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(secondaryText)
                }
            }

            HStack(spacing: 10) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(secondaryText)
                    .frame(width: 18)
                TextField("Price Per Month", text: $pricePerMonth)
                    .font(.subheadline.weight(.semibold))
                    .keyboardType(.numberPad)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 5) {
                Text("Projected Revenue")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(secondaryText)
                Text("ETB \(projectedRevenue.formatted()) / month")
                    .font(.title3.weight(.black))
                    .foregroundStyle(AdminPalette.green)
                Text("\(course.students) students x ETB \(parsedPrice ?? 0)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(secondaryText)
            }
            .padding(14)
            .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))

            Button {
                onSave(course.withPricePerMonth(parsedPrice ?? course.pricePerMonth))
            } label: {
                Text("Update Pricing")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(parsedPrice == nil ? Color.gray.opacity(0.55) : AdminPalette.amber, in: Capsule())
            }
            .disabled(parsedPrice == nil)
            .buttonStyle(AdminPressableButtonStyle())
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                    : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}

private struct AdminAgentFormSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var name: String
    @State private var initials: String
    @State private var status: String
    @State private var location: String
    @State private var country: AdminAgentCountryFilter
    @State private var joined: String
    @State private var referralCode: String
    @State private var students: String
    @State private var revenue: String
    @State private var commission: String

    let title: String
    let submitTitle: String
    let agent: AdminAgent?
    let onSave: (AdminAgent) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && country != .all
            && !referralCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(title: String, submitTitle: String, agent: AdminAgent?, onSave: @escaping (AdminAgent) -> Void) {
        self.title = title
        self.submitTitle = submitTitle
        self.agent = agent
        self.onSave = onSave
        _name = State(initialValue: agent?.name ?? "")
        _initials = State(initialValue: agent?.initials ?? "")
        _status = State(initialValue: agent?.status ?? "ACTIVE")
        _location = State(initialValue: agent?.location ?? "")
        _country = State(initialValue: agent?.country ?? .ethiopia)
        _joined = State(initialValue: agent?.joined ?? "May 2026")
        _referralCode = State(initialValue: agent?.referralCode ?? "")
        _students = State(initialValue: agent.map { "\($0.students)" } ?? "0")
        _revenue = State(initialValue: agent?.revenue ?? "ETB 0")
        _commission = State(initialValue: agent?.commission ?? "ETB 0")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: "person.badge.plus.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AdminPalette.green, in: RoundedRectangle(cornerRadius: 15))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text("Referral profile and commission details")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }
                }

                VStack(spacing: 12) {
                    formField("Full Name", text: $name, symbol: "person.fill")
                    formField("Initials", text: $initials, symbol: "textformat.characters")
                    formField("Location", text: $location, symbol: "location.fill")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Country")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(secondaryText)
                        Picker("Country", selection: $country) {
                            ForEach(AdminAgentCountryFilter.allCases.filter { $0 != .all }) { filter in
                                Text(filter.title).tag(filter)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: 1))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Status")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(secondaryText)
                        Picker("Status", selection: $status) {
                            Text("ACTIVE").tag("ACTIVE")
                            Text("INACTIVE").tag("INACTIVE")
                        }
                        .pickerStyle(.segmented)
                    }

                    formField("Joined", text: $joined, symbol: "calendar")
                    formField("Referral Code", text: $referralCode, symbol: "number")
                    formField("Students", text: $students, symbol: "person.3.fill", keyboard: .numberPad)
                    formField("Revenue", text: $revenue, symbol: "chart.line.uptrend.xyaxis")
                    formField("Commission", text: $commission, symbol: "banknote.fill")
                }

                Button {
                    onSave(
                        AdminAgent(
                            id: agent?.id ?? 0,
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            initials: resolvedInitials,
                            status: status,
                            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                            country: country,
                            joined: joined.trimmingCharacters(in: .whitespacesAndNewlines),
                            referralCode: referralCode.trimmingCharacters(in: .whitespacesAndNewlines),
                            students: Int(students) ?? 0,
                            revenue: revenue.trimmingCharacters(in: .whitespacesAndNewlines),
                            commission: commission.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                    )
                } label: {
                    Text(submitTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(canSave ? AdminPalette.green : Color.gray.opacity(0.55), in: Capsule())
                }
                .disabled(!canSave)
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                    : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private var resolvedInitials: String {
        let cleanInitials = initials.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if !cleanInitials.isEmpty {
            return String(cleanInitials.prefix(3))
        }

        let parts = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        return parts.isEmpty ? "AG" : String(parts).uppercased()
    }

    private func formField(_ label: String, text: Binding<String>, symbol: String, keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 18)

            TextField(label, text: text)
                .font(.subheadline.weight(.semibold))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .words : .never)
                .autocorrectionDisabled(keyboard != .default)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: 1))
    }
}

private struct AdminScheduleClassSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedDay: AdminScheduleDateFilter = .monday
    @State private var title = ""
    @State private var batch = ""
    @State private var startHour = "10"
    @State private var duration = "1.5"
    @State private var fallback = ""

    let onSave: (AdminScheduleSession, AdminScheduleBlock) -> Void

    private var isDarkMode: Bool { colorScheme == .dark }
    private var primaryText: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.10, blue: 0.14) }
    private var secondaryText: Color { isDarkMode ? .white.opacity(0.66) : Color(red: 0.36, green: 0.40, blue: 0.48) }
    private var fieldBackground: Color { isDarkMode ? Color.white.opacity(0.08) : Color(red: 0.95, green: 0.97, blue: 1.0) }
    private var borderColor: Color { isDarkMode ? .white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94) }
    private var parsedHour: Int? { Int(startHour) }
    private var parsedDuration: CGFloat? {
        guard let value = Double(duration) else { return nil }
        return CGFloat(value)
    }
    private var canSave: Bool {
        selectedDay != .all
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !batch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && parsedHour != nil
            && parsedDuration != nil
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(AdminPalette.blue, in: RoundedRectangle(cornerRadius: 15))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Add Class")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(primaryText)
                        Text("Create a scheduled class session")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(secondaryText)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Class Date")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(secondaryText)
                    Picker("Class Date", selection: $selectedDay) {
                        ForEach(AdminScheduleDateFilter.allCases.filter { $0 != .all }) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: 1))
                }

                VStack(spacing: 12) {
                    formField("Class Title", text: $title, symbol: "book.closed.fill")
                    formField("Batch", text: $batch, symbol: "rectangle.3.group.fill")
                    formField("Start Hour 7-21", text: $startHour, symbol: "clock.fill", keyboard: .numberPad)
                    formField("Duration", text: $duration, symbol: "timer", keyboard: .decimalPad)
                    formField("Fallback Link Name", text: $fallback, symbol: "link")
                }

                Button {
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let cleanBatch = batch.trimmingCharacters(in: .whitespacesAndNewlines)
                    let hour = parsedHour ?? 10
                    let session = AdminScheduleSession(
                        id: Int.random(in: 100...999),
                        date: selectedDay.dateTitle,
                        time: "\(hour):00 - \(hour + 1):30",
                        title: "\(cleanTitle) - \(cleanBatch)",
                        fallbackName: fallback.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : fallback,
                        actionTitle: fallback.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Add fallback meeting link" : nil
                    )
                    let block = AdminScheduleBlock(
                        id: Int.random(in: 100...999),
                        title: cleanTitle,
                        batch: cleanBatch,
                        day: selectedDay.dayIndex,
                        startHour: hour,
                        duration: parsedDuration ?? 1.5,
                        color: AdminPalette.blue
                    )
                    onSave(session, block)
                } label: {
                    Text("Add Class")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(canSave ? AdminPalette.blue : Color.gray.opacity(0.55), in: Capsule())
                }
                .disabled(!canSave)
                .buttonStyle(AdminPressableButtonStyle())
            }
            .padding(18)
        }
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.05, green: 0.07, blue: 0.11), Color(red: 0.08, green: 0.12, blue: 0.18)]
                    : [Color(red: 0.96, green: 0.98, blue: 1.0), Color(red: 0.91, green: 0.94, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private func formField(_ label: String, text: Binding<String>, symbol: String, keyboard: UIKeyboardType = .default) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(secondaryText)
                .frame(width: 18)

            TextField(label, text: text)
                .font(.subheadline.weight(.semibold))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .words : .never)
                .autocorrectionDisabled(keyboard != .default)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(fieldBackground, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: 1))
    }
}

private extension View {
    func adminCard(isDarkMode: Bool) -> some View {
        self
            .background(isDarkMode ? Color.white.opacity(0.08) : .white, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isDarkMode ? Color.white.opacity(0.10) : Color(red: 0.86, green: 0.89, blue: 0.94), lineWidth: 1)
            )
            .shadow(color: .black.opacity(isDarkMode ? 0.16 : 0.06), radius: 12, x: 0, y: 7)
    }

    func adminStagger(index: Int, isLoaded: Bool) -> some View {
        self
            .opacity(isLoaded ? 1 : 0)
            .offset(y: isLoaded ? 0 : 14)
            .animation(.spring(response: 0.42, dampingFraction: 0.86).delay(Double(index) * 0.045), value: isLoaded)
    }
}

#Preview {
    AdminView()
}
