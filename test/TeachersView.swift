//
//  TeachersView.swift
//  test
//
//  Created by Mac OS on 4/30/26.
//

import SwiftUI
import Foundation
import UIKit

struct TeachersView: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("teachersDashboardAppearance") private var appearanceRawValue = TeacherDashboardAppearance.light.rawValue
    @State private var isLoaded = false
    @State private var activeTab: TeacherDashboardTab = .home
    @State private var activeClassFilter: TeacherClassFilter = .all
    @State private var activeAssignmentFilter: TeacherAssignmentFilter = .all
    @State private var activeSubmissionFilter: TeacherSubmissionFilter = .all
    @State private var isCreateAssignmentSheetPresented = false
    @State private var editingAssignment: TeacherAssignmentItem?
    @State private var selectedSubmissionsAssignment: TeacherAssignmentItem?
    @State private var selectedSubmission: TeacherStudentSubmission?
    @State private var selectedChatID = 0
    @State private var chatSearchQuery = ""
    @State private var chatDraft = ""
    @State private var isChatRecording = false
    @State private var sendAsAnnouncement = false
    @State private var activeMoreSection: TeacherMoreSection?
    @State private var isAvailabilitySheetPresented = false
    @State private var selectedMaterialClassFilter: TeacherMaterialClassFilter = .all
    @State private var selectedMaterialTypeFilter: TeacherMaterialTypeFilter = .all
    @State private var isUploadMaterialsSheetPresented = false
    @State private var isMaterialDropActive = false
    @State private var editingMaterial: TeacherMaterialItem?
    @State private var deletingMaterial: TeacherMaterialItem?
    @State private var attendanceDate = "04/16/2026"
    @State private var selectedAttendanceClass = "English Level 1A Batch 1"
    @State private var attendanceStudents = TeacherDashboardData.attendanceStudents
    @State private var editingAttendanceStudent: TeacherAttendanceStudent?
    @State private var editedAttendanceName = ""
    @State private var editedAttendanceBatch = ""
    @State private var editedAttendanceJoinTime = ""
    @State private var editedAttendanceParticipation = ""
    @State private var editedAttendanceStatus: TeacherAttendanceStatus = .present
    @State private var isAttendanceSaveSheetPresented = false
    @State private var isAttendanceDateFilterSheetPresented = false
    @State private var attendanceFilterDate = Date()
    @State private var announcements = TeacherDashboardData.announcements
    @State private var selectedAnnouncementClass = "All Classes"
    @State private var isCreateAnnouncementSheetPresented = false
    @State private var editingAnnouncement: TeacherAnnouncementItem?
    @State private var announcementTitleDraft = ""
    @State private var announcementClassDraft = "All classes"
    @State private var announcementMessageDraft = ""
    @State private var isAnnouncementPinnedDraft = false
    @State private var openHelpFAQID = 1
    @State private var isHelpTicketSheetPresented = false
    @State private var helpTicketSubject = ""
    @State private var helpTicketDetails = ""
    @State private var selectedHelpTopic: TeacherHelpTopic?
    @State private var teacherProfileName = TeacherDashboardData.teacherName
    @State private var teacherProfileTitle = "Senior English Teacher"
    @State private var teacherProfileEmail = "sarah.johnson@academy.edu"
    @State private var teacherProfilePhone = "+1 (555) 018-4421"
    @State private var teacherProfileLocation = "Online Campus"
    @State private var teacherProfileBio = "English language instructor focused on live classes, assignments, and student progress."
    @State private var isEditTeacherProfileSheetPresented = false
    @State private var profileNameDraft = ""
    @State private var profileTitleDraft = ""
    @State private var profileEmailDraft = ""
    @State private var profilePhoneDraft = ""
    @State private var profileLocationDraft = ""
    @State private var profileBioDraft = ""
    @State private var isTeacherTwoFactorEnabled = false
    @State private var isLessonCallPresented = false
    @State private var lessonActiveTab: TeacherLessonPanelTab = .chat
    @State private var isLessonFullscreen = false
    @State private var isLessonMuted = false
    @State private var isLessonVideoOff = false
    @State private var isLessonHandRaised = false
    @State private var lessonWhiteboardTool: TeacherWhiteboardTool = .pointer
    @State private var allowStudentDrawing = false
    @State private var lessonChatDraft = ""
    @State private var lessonVoiceEnabled = true
    @State private var lessonMessages = TeacherDashboardData.lessonMessages
    @State private var lessonPeople = TeacherDashboardData.lessonPeople

    private var appearance: TeacherDashboardAppearance {
        get { TeacherDashboardAppearance(rawValue: appearanceRawValue) ?? .light }
        nonmutating set { appearanceRawValue = newValue.rawValue }
    }

    private var isDarkTheme: Bool { colorScheme == .dark }

    private var lessonBackgroundGradient: LinearGradient {
        LinearGradient(
            colors: isDarkTheme
                ? [
                    Color(red: 0.03, green: 0.05, blue: 0.10),
                    Color(red: 0.05, green: 0.14, blue: 0.34),
                    Color(red: 0.02, green: 0.04, blue: 0.09)
                ]
                : [
                    Color(red: 0.94, green: 0.97, blue: 1.0),
                    Color(red: 0.86, green: 0.92, blue: 1.0),
                    Color(red: 0.98, green: 0.99, blue: 1.0)
                ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var lessonChromeBackground: Color {
        isDarkTheme ? Color(red: 0.07, green: 0.10, blue: 0.16) : Color(uiColor: .systemBackground)
    }

    private var lessonChromePrimaryText: Color {
        isDarkTheme ? .white : .primary
    }

    private var lessonChromeSecondaryText: Color {
        isDarkTheme ? .white.opacity(0.62) : .secondary
    }

    private var lessonPanelBackground: Color {
        isDarkTheme ? .white.opacity(0.08) : Color(uiColor: .systemBackground).opacity(0.82)
    }

    private var lessonPanelStroke: Color {
        isDarkTheme ? .white.opacity(0.08) : TeacherDashboardPalette.stroke
    }

    private var lessonControlInactiveBackground: Color {
        isDarkTheme ? Color(red: 0.18, green: 0.23, blue: 0.32) : TeacherDashboardPalette.blue.opacity(0.16)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                TeacherDashboardPalette.background
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    header

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 24) {
                            if activeTab == .classes {
                                classesPage
                                    .transition(.move(edge: .trailing).combined(with: .opacity))
                            } else if activeTab == .work {
                                assignmentsPage
                                    .transition(.move(edge: .trailing).combined(with: .opacity))
                            } else if activeTab == .chat {
                                chatPage
                                    .transition(.move(edge: .trailing).combined(with: .opacity))
                            } else if activeTab == .more {
                                if activeMoreSection == .schedule {
                                    schedulePage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else if activeMoreSection == .materials {
                                    materialsPage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else if activeMoreSection == .attendance {
                                    attendancePage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else if activeMoreSection == .announcements {
                                    announcementsPage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else if activeMoreSection == .help {
                                    helpPage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else if activeMoreSection == .profile {
                                    profilePage
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                } else {
                                    morePage
                                        .transition(.move(edge: .leading).combined(with: .opacity))
                                }
                            } else {
                                dashboardPage
                                    .transition(.move(edge: .leading).combined(with: .opacity))
                            }
                        }
                        .frame(maxWidth: 1180, alignment: .topLeading)
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 118)
                        .frame(maxWidth: .infinity)
                        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: activeTab)
                    }
                }

                bottomNavigation

                if isLessonCallPresented {
                    lessonCallView
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(30)
                }
            }
            .navigationBarHidden(true)
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .sheet(isPresented: $isCreateAssignmentSheetPresented) {
            assignmentSheet(title: "Create Assignment")
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedSubmission) { submission in
            submissionActionSheet(submission)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingAssignment) { assignment in
            assignmentSheet(title: "Edit Assignment", assignment: assignment)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isAvailabilitySheetPresented) {
            availabilitySheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isUploadMaterialsSheetPresented) {
            uploadMaterialsSheet
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingMaterial) { material in
            editMaterialSheet(material)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $deletingMaterial) { material in
            deleteMaterialSheet(material)
                .presentationDetents([.fraction(0.36), .medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingAttendanceStudent) { student in
            editAttendanceSheet(student)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isAttendanceSaveSheetPresented) {
            attendanceSaveSheet
                .presentationDetents([.fraction(0.36), .medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isAttendanceDateFilterSheetPresented) {
            attendanceDateFilterSheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isCreateAnnouncementSheetPresented) {
            createAnnouncementSheet
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isHelpTicketSheetPresented) {
            helpTicketSheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedHelpTopic) { topic in
            helpTopicLearnMoreSheet(topic)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isEditTeacherProfileSheetPresented) {
            editTeacherProfileSheet
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .preferredColorScheme(appearance.colorScheme)
        .onAppear {
            withAnimation(.spring(response: 0.58, dampingFraction: 0.86)) {
                isLoaded = true
            }
        }
    }

    private var dashboardPage: some View {
        VStack(alignment: .leading, spacing: 24) {
            nextClassCard
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            statsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            actionsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 20) {
                    classesList
                        .frame(maxWidth: .infinity, alignment: .topLeading)

                    scheduleActivity
                        .frame(width: 340, alignment: .top)
                }

                VStack(alignment: .leading, spacing: 24) {
                    classesList
                    scheduleActivity
                }
            }
            .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.24)
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(TeacherDashboardData.teacherName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text("Dashboard")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.76))
            }

            Spacer(minLength: 8)

            Button {
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.16), in: Circle())

                    Circle()
                        .fill(TeacherDashboardPalette.emeraldSoft)
                        .frame(width: 11, height: 11)
                        .offset(x: -5, y: 5)
                }
            }
            .buttonStyle(TeacherScaleButtonStyle())

            Text("SJ")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 14)
        .background(
            LinearGradient(
                colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                startPoint: .leading,
                endPoint: .trailing
            )
            .ignoresSafeArea(edges: .top)
        )
        .shadow(color: TeacherDashboardPalette.blueDeep.opacity(0.24), radius: 16, x: 0, y: 8)
    }

    private var lessonCallView: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.width < 860
            let sidePanelWidth = min(max(proxy.size.width * 0.32, 320), 420)

            VStack(spacing: 0) {
                lessonHeader

                if isCompact {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 14) {
                            if isLessonFullscreen {
                                lessonWhiteboard
                                    .frame(minHeight: max(proxy.size.height - 150, 420))
                            } else {
                                lessonParticipantsGrid
                                lessonWhiteboard
                                    .frame(minHeight: max(proxy.size.height * 0.42, 320))
                                lessonSidePanel
                                    .frame(minHeight: 460)
                            }
                        }
                        .padding(12)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    HStack(spacing: 16) {
                        if isLessonFullscreen {
                            lessonWhiteboard
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            VStack(spacing: 16) {
                                lessonParticipantsGrid
                                lessonWhiteboard
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)

                            lessonSidePanel
                                .frame(width: sidePanelWidth)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                lessonControlBar
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .background(lessonBackgroundGradient)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(edges: .bottom)
        .animation(.spring(response: 0.36, dampingFraction: 0.86), value: lessonActiveTab)
        .animation(.spring(response: 0.36, dampingFraction: 0.86), value: isLessonFullscreen)
    }

    private var lessonHeader: some View {
        HStack(spacing: 12) {
            Text("Teaching")
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(TeacherDashboardPalette.emerald, in: Capsule())
                .scaleEffect(isLessonCallPresented ? 1 : 0.94)

            Text("English Level 1A - Batch 1")
                .font(.headline.weight(.bold))
                .foregroundStyle(lessonChromePrimaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Spacer()

            Button {
                endLessonCall()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .black))
                    .foregroundStyle(lessonChromeSecondaryText)
                    .frame(width: 40, height: 40)
                    .background(lessonPanelBackground, in: Circle())
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background(lessonChromeBackground.opacity(isDarkTheme ? 0.86 : 0.94))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(lessonPanelStroke)
                .frame(height: 1)
        }
    }

    private var lessonParticipantsGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text("Participants in class")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(lessonChromePrimaryText)
                Text("\(lessonPeople.count) participants")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(lessonChromeSecondaryText)
            }

            HStack(spacing: 12) {
                lessonParticipantAvatar(initials: "SJ", name: "Sarah Johnson", isTeacher: true, isMuted: false, handRaised: false)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(lessonPeople.filter { $0.role == .student }.enumerated()), id: \.element.id) { index, person in
                            lessonParticipantAvatar(
                                initials: person.initials,
                                name: person.shortName,
                                isTeacher: false,
                                isMuted: person.isMuted,
                                handRaised: person.handRaised
                            )
                            .transition(.scale.combined(with: .opacity))
                            .animation(.spring(response: 0.36, dampingFraction: 0.78).delay(Double(index) * 0.04), value: isLessonCallPresented)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(lessonPanelBackground, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(lessonPanelStroke, lineWidth: 1)
        }
    }

    private func lessonParticipantAvatar(initials: String, name: String, isTeacher: Bool, isMuted: Bool, handRaised: Bool) -> some View {
        VStack(spacing: 7) {
            ZStack(alignment: .topTrailing) {
                Text(initials)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(
                        LinearGradient(
                            colors: isTeacher
                                ? [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald]
                                : [Color(red: 0.27, green: 0.52, blue: 0.98), TeacherDashboardPalette.blueDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .opacity(isMuted ? 0.72 : 1)
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isTeacher ? TeacherDashboardPalette.emeraldSoft : Color.clear, lineWidth: 2)
                    }

                if handRaised {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 22, height: 22)
                        .background(TeacherDashboardPalette.amber, in: Circle())
                        .offset(x: 7, y: -7)
                }

                if isMuted {
                    Image(systemName: "mic.slash.fill")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(.red, in: Circle())
                        .offset(x: 6, y: 48)
                }
            }

            Text(name)
                .font(.caption.weight(.bold))
                .foregroundStyle(isTeacher ? TeacherDashboardPalette.emerald : lessonChromePrimaryText)
                .lineLimit(1)
                .frame(width: 78)
        }
    }

    private var lessonWhiteboard: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    lessonWhiteboardTools
                    Spacer(minLength: 10)
                    lessonStudentDrawingToggle
                }

                VStack(alignment: .leading, spacing: 10) {
                    lessonWhiteboardTools
                    lessonStudentDrawingToggle
                }
            }
            .padding(12)
            .background(Color(uiColor: .secondarySystemBackground))

            ZStack {
                Color(uiColor: .systemGroupedBackground)

                VStack(spacing: 8) {
                    Image(systemName: lessonWhiteboardTool.symbol)
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(TeacherDashboardPalette.blue.opacity(0.38))
                    Text("Whiteboard - Teacher can draw here")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                    Text("Canvas ready for collaborative drawing")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary.opacity(0.72))
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                }
                .multilineTextAlignment(.center)
                .padding(18)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.26), radius: 18, x: 0, y: 10)
    }

    private var lessonWhiteboardTools: some View {
        HStack(spacing: 8) {
            ForEach(TeacherWhiteboardTool.allCases) { tool in
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        lessonWhiteboardTool = tool
                    }
                } label: {
                    Image(systemName: tool.symbol)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(lessonWhiteboardTool == tool ? .white : .secondary)
                        .frame(width: 40, height: 40)
                        .background(lessonWhiteboardTool == tool ? TeacherDashboardPalette.blue : TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 11))
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }

            Button {
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 40)
                    .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 11))
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
    }

    private var lessonStudentDrawingToggle: some View {
        Toggle("Allow Student Drawing", isOn: $allowStudentDrawing)
            .font(.caption.weight(.bold))
            .foregroundStyle(.secondary)
            .tint(TeacherDashboardPalette.emerald)
            .fixedSize()
    }

    private var lessonSidePanel: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                lessonPanelTabButton(.chat)
                lessonPanelTabButton(.people)
            }
            .background(Color(uiColor: .secondarySystemBackground))

            if lessonActiveTab == .chat {
                lessonChatPanel
                    .transition(.opacity.combined(with: .move(edge: .leading)))
            } else {
                lessonPeoplePanel
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.30), radius: 18, x: 0, y: 10)
    }

    private func lessonPanelTabButton(_ tab: TeacherLessonPanelTab) -> some View {
        Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                lessonActiveTab = tab
            }
        } label: {
            Text(tab == .people ? "People (\(lessonPeople.count))" : tab.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(lessonActiveTab == tab ? TeacherDashboardPalette.blue : .secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(lessonActiveTab == tab ? TeacherDashboardPalette.blue : Color.clear)
                        .frame(height: 2)
                }
        }
        .buttonStyle(.plain)
    }

    private var lessonChatPanel: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(Array(lessonMessages.enumerated()), id: \.element.id) { index, message in
                        lessonMessageRow(message)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                            .animation(.spring(response: 0.34, dampingFraction: 0.84).delay(Double(index) * 0.05), value: lessonMessages)
                    }

                    if lessonVoiceEnabled {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Voice Message Enabled - Tap microphone to send a voice message")
                        }
                        .font(.caption.weight(.bold))
                        .foregroundStyle(TeacherDashboardPalette.emerald)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(TeacherDashboardPalette.emerald.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(14)
            }

            VStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                        lessonVoiceEnabled.toggle()
                    }
                } label: {
                    Label("HOLD TO SPEAK", systemImage: "mic.fill")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(TeacherDashboardPalette.emerald, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(TeacherScaleButtonStyle())

                HStack(spacing: 8) {
                    TextField("Type a message (optional)...", text: $lessonChatDraft)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 11))
                        .overlay {
                            RoundedRectangle(cornerRadius: 11)
                                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                        }
                        .submitLabel(.send)
                        .onSubmit(sendLessonChatMessage)

                    Button {
                        sendLessonChatMessage()
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
            }
            .padding(14)
            .background(Color(uiColor: .secondarySystemBackground))
        }
    }

    private func lessonMessageRow(_ message: TeacherLessonMessage) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(message.initials)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(message.isTeacher ? TeacherDashboardPalette.emeraldSoft : TeacherDashboardPalette.blue, in: Circle())

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(message.author)
                        .font(.caption.weight(.black))
                        .foregroundStyle(.primary)
                    Text(message.timestamp)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                }

                Text(message.content)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(message.isTeacher ? .white : .primary)
                    .padding(10)
                    .background(message.isTeacher ? TeacherDashboardPalette.blue : Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 10))
            }

            Spacer(minLength: 0)
        }
    }

    private var lessonPeoplePanel: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(lessonPeople.enumerated()), id: \.element.id) { index, person in
                    lessonPersonRow(person)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.34, dampingFraction: 0.84).delay(Double(index) * 0.04), value: lessonPeople)

                    if person.id != lessonPeople.last?.id {
                        Divider()
                    }
                }
            }
        }
    }

    private func lessonPersonRow(_ person: TeacherLessonPerson) -> some View {
        HStack(spacing: 12) {
            Text(person.initials)
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(person.role == .teacher ? TeacherDashboardPalette.emeraldSoft : TeacherDashboardPalette.blue, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(person.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(person.role.title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(person.role == .teacher ? TeacherDashboardPalette.emerald : .secondary)
            }

            Spacer()

            HStack(spacing: 6) {
                lessonStatusIcon(symbol: person.isMuted ? "mic.slash.fill" : "mic.fill", isActive: !person.isMuted, inactiveColor: .red)
                lessonStatusIcon(symbol: person.isVideoOn ? "video.fill" : "video.slash.fill", isActive: person.isVideoOn, inactiveColor: .secondary)
            }

            Button {
                toggleLessonPersonMute(person.id)
            } label: {
                Text(person.isMuted ? "UNMUTE" : "MUTE")
                    .font(.caption.weight(.black))
                    .foregroundStyle(person.isMuted ? Color.primary : Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(person.isMuted ? Color.primary.opacity(0.10) : TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
        .padding(14)
    }

    private func lessonStatusIcon(symbol: String, isActive: Bool, inactiveColor: Color) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(isActive ? TeacherDashboardPalette.emerald : inactiveColor)
            .frame(width: 30, height: 30)
            .background((isActive ? TeacherDashboardPalette.emerald : inactiveColor).opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }

    private var lessonControlBar: some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    lessonControlButton(symbol: isLessonMuted ? "mic.slash.fill" : "mic.fill", label: isLessonMuted ? "Unmute" : "Mute", isActive: isLessonMuted) {
                        isLessonMuted.toggle()
                    }
                    lessonControlButton(symbol: isLessonVideoOff ? "video.slash.fill" : "video.fill", label: isLessonVideoOff ? "Start Video" : "Stop Video", isActive: isLessonVideoOff) {
                        isLessonVideoOff.toggle()
                    }
                    lessonControlButton(symbol: "square.and.arrow.up", label: "Share", isActive: false) {}
                    lessonControlButton(symbol: "hand.raised.fill", label: isLessonHandRaised ? "Lower Hand" : "Raise Hand", isActive: isLessonHandRaised) {
                        isLessonHandRaised.toggle()
                    }
                    lessonControlButton(symbol: "pencil.tip", label: "Whiteboard", isActive: false) {
                        isLessonFullscreen.toggle()
                    }
                    lessonControlButton(symbol: "message.fill", label: "Chat", isActive: lessonActiveTab == .chat) {
                        lessonActiveTab = .chat
                        isLessonFullscreen = false
                    }
                    lessonControlButton(symbol: "person.3.fill", label: "Participants", isActive: lessonActiveTab == .people) {
                        lessonActiveTab = .people
                        isLessonFullscreen = false
                    }
                    lessonControlButton(symbol: isLessonFullscreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right", label: "Fullscreen", isActive: isLessonFullscreen) {
                        isLessonFullscreen.toggle()
                    }
                }
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity)
            }

            Button {
                endLessonCall()
            } label: {
                Label("END CLASS", systemImage: "xmark")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 13)
                    .background(.red, in: Capsule())
                    .shadow(color: .red.opacity(0.28), radius: 10, x: 0, y: 6)
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
        .padding(.vertical, 12)
        .background(lessonChromeBackground)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(lessonPanelStroke)
                .frame(height: 1)
        }
    }

    private func lessonControlButton(symbol: String, label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(isActive ? Color.white : (isDarkTheme ? Color.white : TeacherDashboardPalette.blueDeep))
                .frame(width: 46, height: 46)
                .background(isActive ? .red : lessonControlInactiveBackground, in: Circle())
                .overlay {
                    Circle()
                        .stroke(lessonPanelStroke, lineWidth: 1)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
        .accessibilityLabel(label)
    }

    private func startLessonCall() {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            lessonActiveTab = .chat
            isLessonFullscreen = false
            isLessonCallPresented = true
        }
    }

    private func endLessonCall() {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
            isLessonCallPresented = false
            isLessonFullscreen = false
            isLessonMuted = false
            isLessonVideoOff = false
            isLessonHandRaised = false
        }
    }

    private func sendLessonChatMessage() {
        let trimmed = lessonChatDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            lessonMessages.append(
                TeacherLessonMessage(
                    id: UUID().uuidString,
                    author: "Prof. Sarah Johnson",
                    initials: "SJ",
                    content: trimmed,
                    timestamp: formattedLessonTime(Date()),
                    isTeacher: true
                )
            )
            lessonChatDraft = ""
        }
    }

    private func toggleLessonPersonMute(_ id: String) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            guard let index = lessonPeople.firstIndex(where: { $0.id == id }) else { return }
            lessonPeople[index].isMuted.toggle()
        }
    }

    private func formattedLessonTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    private var nextClassCard: some View {
        let classItem = TeacherDashboardData.nextClass

        return VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(TeacherDashboardPalette.emeraldSoft)
                        .frame(width: 9, height: 9)
                    Text("NEXT CLASS")
                        .font(.caption.weight(.black))
                        .tracking(1.4)
                        .foregroundStyle(TeacherDashboardPalette.emeraldSoft)
                }

                Text(classItem.name)
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)

                Text(classItem.timePrefix)
                    .font(.title.weight(.bold))
                    .foregroundStyle(.white.opacity(0.78))

                Text(classItem.students)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))

                Label("Backup: \(classItem.fallback)", systemImage: "link")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
            }

            Button {
                startLessonCall()
            } label: {
                Label("START CLASS", systemImage: "play.fill")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 17)
                    .background(
                        LinearGradient(
                            colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18)
                    )
                    .shadow(color: TeacherDashboardPalette.emerald.opacity(0.36), radius: 14, x: 0, y: 8)
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
        .padding(26)
        .background(
            LinearGradient(
                colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28)
        )
        .shadow(color: TeacherDashboardPalette.blueDeep.opacity(0.28), radius: 22, x: 0, y: 14)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 14)], spacing: 14) {
            ForEach(TeacherDashboardData.stats) { stat in
                VStack(alignment: .leading, spacing: 14) {
                    Image(systemName: stat.symbol)
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(
                            LinearGradient(colors: stat.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 13)
                        )

                    Text(stat.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(.primary)

                    if let progress = stat.progress {
                        ProgressView(value: progress)
                            .tint(TeacherDashboardPalette.emerald)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 156, alignment: .leading)
                .padding(18)
                .dashboardCard(cornerRadius: 20)
            }
        }
    }

    private var actionsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 14)], spacing: 14) {
            ForEach(TeacherDashboardData.actions) { action in
                Button {
                    handleHomeAction(action)
                } label: {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(alignment: .top) {
                            Image(systemName: action.symbol)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 50, height: 50)
                                .background(
                                    LinearGradient(colors: action.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                    in: RoundedRectangle(cornerRadius: 14)
                                )

                            Spacer()

                            Image(systemName: "arrow.right")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.secondary)
                        }

                        Text(action.title)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)

                        Text(action.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 134, alignment: .leading)
                    .padding(18)
                    .background(
                        LinearGradient(colors: action.backgroundColors, startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 20)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                    }
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }
        }
    }

    private func handleHomeAction(_ action: TeacherDashboardAction) {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
            switch action.destination {
            case .createAssignment:
                activeTab = .work
                activeMoreSection = nil
                selectedSubmissionsAssignment = nil
                isCreateAssignmentSheetPresented = true
            case .uploadMaterials:
                activeTab = .more
                activeMoreSection = .materials
                isUploadMaterialsSheetPresented = true
            case .announcements:
                activeTab = .more
                activeMoreSection = .announcements
            }
        }
    }

    private var classesList: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("My Classes")
                .font(.title2.weight(.bold))

            VStack(spacing: 14) {
                ForEach(TeacherDashboardData.classes) { classItem in
                    classCard(classItem)
                }
            }
        }
    }

    private var classesPage: some View {
        VStack(alignment: .leading, spacing: 24) {
            classesPageHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            VStack(spacing: 18) {
                if filteredManagedClasses.isEmpty {
                    emptyClassesState
                } else {
                    ForEach(Array(filteredManagedClasses.enumerated()), id: \.element.id) { index, classItem in
                        managedClassCard(classItem)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(
                                .spring(response: 0.48, dampingFraction: 0.84).delay(Double(index) * 0.06),
                                value: activeClassFilter
                            )
                    }
                }
            }
        }
    }

    private var classesPageHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("My Classes")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Text("\(TeacherDashboardData.managedClasses.count) classes assigned")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(TeacherClassFilter.allCases) { filter in
                        classFilterButton(filter)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private func classFilterButton(_ filter: TeacherClassFilter) -> some View {
        let isActive = activeClassFilter == filter

        return Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                activeClassFilter = filter
            }
        } label: {
            HStack(spacing: 8) {
                Text(filter.title)
                    .font(.subheadline.weight(.bold))
                Text("\(classCount(for: filter))")
                    .font(.caption.weight(.black))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(isActive ? .white.opacity(0.18) : TeacherDashboardPalette.blue.opacity(0.10), in: Capsule())
            }
            .foregroundStyle(isActive ? .white : (filter == .archived ? .secondary : TeacherDashboardPalette.blue))
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .background(isActive ? TeacherDashboardPalette.blue : TeacherDashboardPalette.card, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(isActive ? Color.clear : TeacherDashboardPalette.stroke, lineWidth: 1.5)
            }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var emptyClassesState: some View {
        VStack(spacing: 12) {
            Image(systemName: "archivebox.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 68, height: 68)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

            Text("No archived classes")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            Text("Archived classes will appear here when they are available.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .dashboardCard(cornerRadius: 22)
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
    }

    private var filteredManagedClasses: [TeacherManagedClassItem] {
        switch activeClassFilter {
        case .all:
            return TeacherDashboardData.managedClasses
        case .active:
            return TeacherDashboardData.managedClasses.filter(\.isActive)
        case .archived:
            return TeacherDashboardData.managedClasses.filter { !$0.isActive }
        }
    }

    private func classCount(for filter: TeacherClassFilter) -> Int {
        switch filter {
        case .all:
            return TeacherDashboardData.managedClasses.count
        case .active:
            return TeacherDashboardData.managedClasses.filter(\.isActive).count
        case .archived:
            return TeacherDashboardData.managedClasses.filter { !$0.isActive }.count
        }
    }

    private func managedClassCard(_ classItem: TeacherManagedClassItem) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 18) {
                    managedClassSummary(classItem)
                    Spacer(minLength: 16)
                    startClassButton
                }

                VStack(alignment: .leading, spacing: 18) {
                    managedClassSummary(classItem)
                    startClassButton
                }
            }

            Divider()

            classCapacity(classItem)

            Divider()

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 10)], spacing: 10) {
                ForEach(TeacherDashboardData.classActions) { action in
                    classActionButton(action)
                }
            }

            Divider()

            classRosterPreview(classItem)
        }
        .padding(20)
        .dashboardCard(cornerRadius: 24)
    }

    private func managedClassSummary(_ classItem: TeacherManagedClassItem) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(classItem.title)
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            HStack(spacing: 10) {
                classBadge(classItem.subject, foreground: TeacherDashboardPalette.emerald, background: TeacherDashboardPalette.emerald.opacity(0.12))
                classBadge(classItem.level, foreground: TeacherDashboardPalette.blue, background: TeacherDashboardPalette.blue.opacity(0.12))
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(classItem.professor)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Text(classItem.schedule)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Label("Fallback meeting: \(classItem.fallback)", systemImage: "paperclip")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
        }
    }

    private func classBadge(_ text: String, foreground: Color, background: Color) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(background, in: Capsule())
            .lineLimit(1)
    }

    private func classCapacity(_ classItem: TeacherManagedClassItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(classItem.enrolled) / \(classItem.capacity) students enrolled")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(classItem.capacityPercentage.rounded()))% capacity")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.primary)
            }

            ProgressView(value: classItem.capacityProgress)
                .tint(classItem.capacityColor)
                .scaleEffect(y: 1.35)
        }
    }

    private func classActionButton(_ action: TeacherClassAction) -> some View {
        Button {
        } label: {
            VStack(spacing: 7) {
                Image(systemName: action.symbol)
                    .font(.system(size: 20, weight: .bold))
                Text(action.title)
                    .font(.caption.weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .foregroundStyle(TeacherDashboardPalette.blue)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(TeacherDashboardPalette.blue.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(TeacherDashboardPalette.blue.opacity(0.18), lineWidth: 1.5)
            }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func classRosterPreview(_ classItem: TeacherManagedClassItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Class Roster Preview")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Array(classItem.students.enumerated()), id: \.offset) { index, initials in
                        studentAvatar(initials)
                            .transition(.scale.combined(with: .opacity))
                            .animation(
                                .spring(response: 0.36, dampingFraction: 0.76).delay(Double(index) * 0.04),
                                value: activeClassFilter
                            )
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func studentAvatar(_ initials: String) -> some View {
        VStack(spacing: 7) {
            Text(initials)
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(TeacherDashboardPalette.blue, in: Circle())
                .shadow(color: TeacherDashboardPalette.blue.opacity(0.20), radius: 8, x: 0, y: 5)

            Text(TeacherDashboardData.studentNames[initials] ?? "Student")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: 68)
    }

    private var assignmentsPage: some View {
        VStack(alignment: .leading, spacing: 24) {
            if let assignment = selectedSubmissionsAssignment {
                submissionsPage(for: assignment)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                assignmentsHeader
                    .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

                assignmentStatsGrid
                    .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

                assignmentTabs
                    .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.14)

                VStack(spacing: 16) {
                    if filteredAssignments.isEmpty {
                        emptyAssignmentsState
                    } else {
                        ForEach(Array(filteredAssignments.enumerated()), id: \.element.id) { index, assignment in
                            assignmentCard(assignment)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                .animation(
                                    .spring(response: 0.48, dampingFraction: 0.84).delay(Double(index) * 0.06),
                                    value: activeAssignmentFilter
                                )
                        }
                    }
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
    }

    private var assignmentsHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 18) {
                assignmentsTitle
                Spacer(minLength: 12)
                createAssignmentButton
            }

            VStack(alignment: .leading, spacing: 18) {
                assignmentsTitle
                createAssignmentButton
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var assignmentsTitle: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Assignments")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
            Text("Track submissions, grading, and deadlines")
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var createAssignmentButton: some View {
        Button {
            isCreateAssignmentSheetPresented = true
        } label: {
            Label("CREATE ASSIGNMENT", systemImage: "plus")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(minWidth: 220, maxWidth: .infinity)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: TeacherDashboardPalette.emerald.opacity(0.22), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var assignmentStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
            ForEach(TeacherDashboardData.assignmentStats) { stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                }
                .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
                .padding(18)
                .dashboardCard(cornerRadius: 18)
            }
        }
    }

    private var assignmentTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(TeacherAssignmentFilter.allCases) { filter in
                    assignmentTabButton(filter)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func assignmentTabButton(_ filter: TeacherAssignmentFilter) -> some View {
        let isActive = activeAssignmentFilter == filter

        return Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                activeAssignmentFilter = filter
            }
        } label: {
            Text(filter.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(isActive ? .white : .secondary)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(isActive ? TeacherDashboardPalette.blue : TeacherDashboardPalette.card, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(isActive ? Color.clear : TeacherDashboardPalette.stroke, lineWidth: 1.5)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var emptyAssignmentsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 68, height: 68)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

            Text("No assignments found")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            Text("Assignments matching this filter will appear here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .dashboardCard(cornerRadius: 22)
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
    }

    private var filteredAssignments: [TeacherAssignmentItem] {
        switch activeAssignmentFilter {
        case .all:
            return TeacherDashboardData.assignments
        case .active:
            return TeacherDashboardData.assignments.filter { $0.status == .active }
        case .grading:
            return TeacherDashboardData.assignments.filter { $0.status == .grading }
        case .completed:
            return TeacherDashboardData.assignments.filter { $0.status == .completed }
        }
    }

    private func assignmentCard(_ assignment: TeacherAssignmentItem) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Text(assignment.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                Spacer(minLength: 8)

                assignmentStatusBadge(assignment.status)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    assignmentInfoPill("\(assignment.className) - \(assignment.batch)", symbol: "book.fill")
                    assignmentDueText(assignment)
                    Spacer()
                    Text("\(assignment.points) points")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    assignmentInfoPill("\(assignment.className) - \(assignment.batch)", symbol: "book.fill")
                    assignmentDueText(assignment)
                    Text("\(assignment.points) points")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.bottom, 2)

            Divider()

            HStack(spacing: 10) {
                ForEach(assignment.submissionTypes, id: \.self) { type in
                    assignmentSubmissionChip(type)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("\(assignment.submitted) of \(assignment.total) submitted")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(assignment.percentage)%")
                        .font(.title3.weight(.black))
                        .foregroundStyle(.primary)
                }

                ProgressView(value: Double(assignment.percentage) / 100)
                    .tint(assignment.progressColor)
                    .scaleEffect(y: 1.25)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    viewSubmissionsButton(assignment)
                    editAssignmentButton(assignment)
                }

                VStack(spacing: 10) {
                    viewSubmissionsButton(assignment)
                    editAssignmentButton(assignment)
                }
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private func assignmentStatusBadge(_ status: TeacherAssignmentStatus) -> some View {
        Text(status.title)
            .font(.caption.weight(.black))
            .foregroundStyle(status.foregroundColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(status.backgroundColor, in: Capsule())
            .lineLimit(1)
    }

    private func assignmentInfoPill(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
    }

    private func assignmentDueText(_ assignment: TeacherAssignmentItem) -> some View {
        Text(assignment.dueText)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(assignment.dueColor)
    }

    private func assignmentSubmissionChip(_ type: TeacherSubmissionType) -> some View {
        Label(type.title, systemImage: type.symbol)
            .font(.caption.weight(.bold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.primary.opacity(0.035), in: Capsule())
    }

    private func viewSubmissionsButton(_ assignment: TeacherAssignmentItem) -> some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
                activeSubmissionFilter = .all
                selectedSubmissionsAssignment = assignment
            }
        } label: {
            Label("SUBMISSIONS", systemImage: "eye.fill")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func editAssignmentButton(_ assignment: TeacherAssignmentItem) -> some View {
        Button {
            editingAssignment = assignment
        } label: {
            Label("EDIT", systemImage: "pencil")
                .font(.subheadline.weight(.black))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 13))
                .overlay {
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(TeacherDashboardPalette.blue.opacity(0.24), lineWidth: 1.5)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func submissionsPage(for assignment: TeacherAssignmentItem) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            submissionAssignmentHeader(assignment)
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            submissionStatsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            submissionFilterTabs
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.14)

            submissionsTable
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.20)

            notSubmittedSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.28)
        }
    }

    private func submissionAssignmentHeader(_ assignment: TeacherAssignmentItem) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 16) {
                submissionsBackButton
                VStack(alignment: .leading, spacing: 8) {
                    Text(assignment.title)
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                    Text("\(assignment.className) - \(assignment.batch)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 7) {
                    Text("Due Date")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white.opacity(0.76))
                    Text("April 20, 2026")
                        .font(.title2.weight(.black))
                        .foregroundStyle(.white)
                    Text("Total Points: \(assignment.points)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }
            }

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    submissionsBackButton
                    Spacer()
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(assignment.title)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                    Text("\(assignment.className) - \(assignment.batch)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Due Date")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white.opacity(0.76))
                        Text("April 20, 2026")
                            .font(.title2.weight(.black))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Text("Total Points: \(assignment.points)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }
            }
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [TeacherDashboardPalette.blueDeep, Color(red: 0.04, green: 0.12, blue: 0.34)],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .shadow(color: TeacherDashboardPalette.blueDeep.opacity(0.26), radius: 16, x: 0, y: 9)
    }

    private var submissionsBackButton: some View {
        Button {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                selectedSubmissionsAssignment = nil
            }
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.16), in: Circle())
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var submissionStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 14) {
            ForEach(Array(TeacherDashboardData.submissionStats.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(stat.value)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                }
                .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
                .padding(18)
                .dashboardCard(cornerRadius: 18)
                .transition(.scale(scale: 0.94).combined(with: .opacity))
                .animation(.spring(response: 0.40, dampingFraction: 0.82).delay(Double(index) * 0.05), value: selectedSubmissionsAssignment?.id)
            }
        }
    }

    private var submissionFilterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TeacherSubmissionFilter.allCases) { filter in
                    Button {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                            activeSubmissionFilter = filter
                        }
                    } label: {
                        Text(filter.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(activeSubmissionFilter == filter ? .white : .secondary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(activeSubmissionFilter == filter ? TeacherDashboardPalette.blueDeep : TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 11))
                            .overlay {
                                RoundedRectangle(cornerRadius: 11)
                                    .stroke(activeSubmissionFilter == filter ? Color.clear : TeacherDashboardPalette.stroke, lineWidth: 1)
                            }
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
            }
            .padding(8)
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private var filteredSubmissions: [TeacherStudentSubmission] {
        if activeSubmissionFilter == .all {
            return TeacherDashboardData.submissions
        }
        return TeacherDashboardData.submissions.filter { $0.status.filter == activeSubmissionFilter }
    }

    private var submissionsTable: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    submissionsTableHeader

                    ForEach(Array(filteredSubmissions.enumerated()), id: \.element.id) { index, submission in
                        submissionRow(submission)
                            .background(index.isMultiple(of: 2) ? Color.primary.opacity(0.018) : Color.clear)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.04), value: activeSubmissionFilter)

                        if submission.id != filteredSubmissions.last?.id {
                            Divider()
                                .padding(.horizontal, 14)
                        }
                    }
                }
                .frame(minWidth: 900, alignment: .leading)
            }
        }
        .dashboardCard(cornerRadius: 18)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var submissionsTableHeader: some View {
        HStack(spacing: 0) {
            submissionHeaderCell("Student", width: 250, alignment: .leading)
            submissionHeaderCell("Status", width: 130, alignment: .leading)
            submissionHeaderCell("Submission Time", width: 180, alignment: .leading)
            submissionHeaderCell("Type", width: 90, alignment: .center)
            submissionHeaderCell("Grade", width: 110, alignment: .leading)
            submissionHeaderCell("Action", width: 140, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(Color.primary.opacity(0.045))
    }

    private func submissionHeaderCell(_ title: String, width: CGFloat, alignment: Alignment) -> some View {
        Text(title)
            .font(.caption.weight(.black))
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .frame(width: width, alignment: alignment)
    }

    private func submissionRow(_ submission: TeacherStudentSubmission) -> some View {
        HStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(submission.initials)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(TeacherDashboardPalette.blueDeep, in: Circle())
                Text(submission.studentName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .frame(width: 250, alignment: .leading)

            submissionStatusBadge(submission.status)
                .frame(width: 130, alignment: .leading)

            Text(submission.submissionTime)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(width: 180, alignment: .leading)

            Image(systemName: "doc.text")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.secondary)
                .frame(width: 90, alignment: .center)

            Text(submission.grade ?? "-")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.primary)
                .frame(width: 110, alignment: .leading)

            Button {
                selectedSubmission = submission
            } label: {
                Text(submission.action.title)
                    .font(.caption.weight(.black))
                    .foregroundStyle(submission.action == .grade ? .white : TeacherDashboardPalette.blueDeep)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(submission.action == .grade ? TeacherDashboardPalette.emerald : TeacherDashboardPalette.blueSoft.opacity(0.8), in: RoundedRectangle(cornerRadius: 11))
            }
            .buttonStyle(TeacherScaleButtonStyle())
            .frame(width: 140, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }

    private func submissionStatusBadge(_ status: TeacherStudentSubmissionStatus) -> some View {
        Text(status.title)
            .font(.caption.weight(.black))
            .foregroundStyle(status.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(status.color.opacity(0.12), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(status.color.opacity(0.22), lineWidth: 1)
            }
    }

    private var notSubmittedSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Not Submitted (\(TeacherDashboardData.notSubmittedStudents.count))")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(Array(TeacherDashboardData.notSubmittedStudents.enumerated()), id: \.element.id) { index, student in
                    notSubmittedStudentCard(student)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.05), value: selectedSubmissionsAssignment?.id)
                }
            }
        }
        .padding(22)
        .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.red.opacity(0.20), lineWidth: 1.5)
        }
    }

    private func notSubmittedStudentCard(_ student: TeacherNotSubmittedStudent) -> some View {
        HStack(spacing: 14) {
            notSubmittedStudentIdentity(student)
            Spacer(minLength: 12)
            sendReminderButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.red.opacity(0.12), lineWidth: 1)
        }
    }

    private func notSubmittedStudentIdentity(_ student: TeacherNotSubmittedStudent) -> some View {
        HStack(spacing: 12) {
            Text(student.initials)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(.red, in: Circle())
            Text(student.name)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
        }
    }

    private var sendReminderButton: some View {
        Button {
        } label: {
            Label("SEND REMINDER", systemImage: "arrow.up.right")
                .font(.caption.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.red, in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func submissionActionSheet(_ submission: TeacherStudentSubmission) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Text(submission.initials)
                            .font(.title3.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(TeacherDashboardPalette.blueDeep, in: Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text(submission.action == .grade ? "Grade Submission" : "Review Submission")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text(submission.studentName)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        submissionSheetRow(label: "Status", value: submission.status.title)
                        submissionSheetRow(label: "Submitted", value: submission.submissionTime)
                        submissionSheetRow(label: "Current Grade", value: submission.grade ?? "Not graded")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Feedback")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            Text("Review the student's essay file, add comments, and save the result from your grading workflow.")
                                .font(.body.weight(.medium))
                                .foregroundStyle(.secondary)
                                .lineSpacing(3)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        selectedSubmission = nil
                    } label: {
                        Label(submission.action == .grade ? "MARK AS REVIEWED" : "DONE", systemImage: "checkmark.circle.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(TeacherDashboardPalette.emerald, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        selectedSubmission = nil
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func submissionSheetRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.primary)
        }
        .padding(14)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
    }

    private func assignmentSheet(title: String, assignment: TeacherAssignmentItem? = nil) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                        Text(assignment == nil ? "Set up a new assignment for a class." : "Update assignment details and settings.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 12) {
                        assignmentSheetField(
                            title: "Title",
                            value: assignment?.title ?? "New assignment",
                            symbol: "doc.text.fill"
                        )
                        assignmentSheetField(
                            title: "Class",
                            value: assignment.map { "\($0.className) - \($0.batch)" } ?? "Select class",
                            symbol: "book.fill"
                        )
                        assignmentSheetField(
                            title: "Due Date",
                            value: assignment?.dueDate ?? "2026-04-30",
                            symbol: "calendar"
                        )
                        assignmentSheetField(
                            title: "Points",
                            value: assignment.map { "\($0.points) points" } ?? "100 points",
                            symbol: "number"
                        )
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Submission Types")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)

                        HStack(spacing: 10) {
                            ForEach(assignment?.submissionTypes ?? [.file, .text], id: \.self) { type in
                                assignmentSubmissionChip(type)
                            }
                        }
                    }
                    .padding(16)
                    .dashboardCard(cornerRadius: 18)

                    Button {
                        isCreateAssignmentSheetPresented = false
                        editingAssignment = nil
                    } label: {
                        Text(assignment == nil ? "CREATE ASSIGNMENT" : "SAVE CHANGES")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(20)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        isCreateAssignmentSheetPresented = false
                        editingAssignment = nil
                    }
                }
            }
        }
    }

    private func assignmentSheetField(title: String, value: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 38, height: 38)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            Spacer()
        }
        .padding(16)
        .dashboardCard(cornerRadius: 18)
    }

    private var chatPage: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 0) {
                chatSidebar
                    .frame(width: 330)
                chatWindow
                    .frame(maxWidth: .infinity)
            }
            .frame(minHeight: 640)
            .dashboardCard(cornerRadius: 24)
            .clipShape(RoundedRectangle(cornerRadius: 24))

            VStack(spacing: 18) {
                chatSidebar
                chatWindow
            }
        }
        .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)
    }

    private var chatSidebar: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Messages")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.primary)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.secondary)

                TextField("Search classes", text: $chatSearchQuery)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(Color.primary.opacity(0.045), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }

            VStack(spacing: 0) {
                if filteredChats.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(TeacherDashboardPalette.blue)
                        Text("No chats found")
                            .font(.headline.weight(.bold))
                        Text("Try another class name.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 34)
                } else {
                    ForEach(Array(filteredChats.enumerated()), id: \.element.id) { index, chat in
                        chatListRow(chat)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            .animation(
                                .spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.04),
                                value: chatSearchQuery
                            )

                        if chat.id != filteredChats.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(TeacherDashboardPalette.card)
    }

    private func chatListRow(_ chat: TeacherChatListItem) -> some View {
        let isSelected = selectedChatID == chat.id

        return Button {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                selectedChatID = chat.id
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 10) {
                    Text(chat.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if chat.unread > 0 {
                        Text("\(chat.unread)")
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .frame(minWidth: 24, minHeight: 24)
                            .background(TeacherDashboardPalette.emerald, in: Circle())
                            .transition(.scale.combined(with: .opacity))
                    }
                }

                Text(chat.lastMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(chat.timestamp)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary.opacity(0.78))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? TeacherDashboardPalette.purple.opacity(0.10) : Color.clear, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var chatWindow: some View {
        let chat = selectedChat

        return VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(chat.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Circle()
                            .fill(TeacherDashboardPalette.emerald)
                            .frame(width: 10, height: 10)
                        Text(chat.students)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()
            }
            .padding(20)
            .background(TeacherDashboardPalette.card)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(TeacherDashboardPalette.stroke)
                    .frame(height: 1)
            }

            VStack(alignment: .leading, spacing: 16) {
                pinnedMessage(chat)

                if chat.voiceEnabled {
                    voiceEnabledNotice
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }

                holdToSpeakButton

                announcementToggle

                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 380, alignment: .topLeading)
            .background(Color.primary.opacity(0.025))

            chatInputBar
        }
        .background(Color.primary.opacity(0.025))
    }

    private func pinnedMessage(_ chat: TeacherChatDetail) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.amber)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 5) {
                Text("Pinned:")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(chat.pinned)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("10:40 AM")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary.opacity(0.76))
                    .padding(.top, 3)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TeacherDashboardPalette.amber.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(TeacherDashboardPalette.amber)
                .frame(width: 4)
                .padding(.vertical, 10)
        }
    }

    private var voiceEnabledNotice: some View {
        HStack(spacing: 12) {
            Image(systemName: "mic.fill")
                .font(.system(size: 18, weight: .bold))
            Text("Voice Message Enabled - Tap microphone to voice message")
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
        }
        .foregroundStyle(TeacherDashboardPalette.emerald)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TeacherDashboardPalette.emerald.opacity(0.11), in: RoundedRectangle(cornerRadius: 15))
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(TeacherDashboardPalette.emerald.opacity(0.22), lineWidth: 1)
        }
    }

    private var holdToSpeakButton: some View {
        HStack(spacing: 10) {
            Image(systemName: "mic.fill")
                .font(.system(size: 23, weight: .bold))
            Text(isChatRecording ? "RECORDING..." : "HOLD TO SPEAK")
                .font(.headline.weight(.black))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(isChatRecording ? TeacherDashboardPalette.emerald.opacity(0.82) : TeacherDashboardPalette.emerald, in: RoundedRectangle(cornerRadius: 16))
        .scaleEffect(isChatRecording ? 0.98 : 1)
        .shadow(color: isChatRecording ? TeacherDashboardPalette.emerald.opacity(0.26) : .clear, radius: 12, x: 0, y: 7)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isChatRecording {
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                            isChatRecording = true
                        }
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                        isChatRecording = false
                    }
                }
        )
    }

    private var announcementToggle: some View {
        Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                sendAsAnnouncement.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "megaphone.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(sendAsAnnouncement ? TeacherDashboardPalette.blue : .secondary)
                Text("Send as announcement")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: sendAsAnnouncement ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(sendAsAnnouncement ? TeacherDashboardPalette.blue : .secondary)
            }
            .padding(14)
            .background(Color.primary.opacity(0.065), in: RoundedRectangle(cornerRadius: 15))
        }
        .buttonStyle(.plain)
    }

    private var chatInputBar: some View {
        HStack(spacing: 12) {
            TextField("Type a message", text: $chatDraft)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.send)
                .onSubmit(sendChatMessage)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                }

            Button {
                sendChatMessage()
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 50, height: 50)
                    .background(chatDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.secondary.opacity(0.45) : TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(TeacherScaleButtonStyle())
            .disabled(chatDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(20)
        .background(TeacherDashboardPalette.card)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TeacherDashboardPalette.stroke)
                .frame(height: 1)
        }
    }

    private var filteredChats: [TeacherChatListItem] {
        let query = chatSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return TeacherDashboardData.chats }
        return TeacherDashboardData.chats.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    private var selectedChat: TeacherChatDetail {
        TeacherDashboardData.chatDetails.first { $0.id == selectedChatID } ?? TeacherDashboardData.chatDetails[0]
    }

    private func sendChatMessage() {
        let trimmed = chatDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            chatDraft = ""
            sendAsAnnouncement = false
        }
    }

    private var morePage: some View {
        VStack(alignment: .leading, spacing: 24) {
            moreHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 14)], spacing: 14) {
                ForEach(Array(TeacherDashboardData.moreItems.enumerated()), id: \.element.id) { index, item in
                    moreButtonCard(item)
                        .transition(.scale(scale: 0.94).combined(with: .opacity))
                        .animation(
                            .spring(response: 0.46, dampingFraction: 0.82).delay(Double(index) * 0.05),
                            value: activeTab
                        )
                }
            }
        }
    }

    private var moreHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("More")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Text("Manage class tools, resources, and account settings.")
                .font(.title3.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private func moreButtonCard(_ item: TeacherMoreItem) -> some View {
        Button {
            if let destination = item.destination {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
                    activeMoreSection = destination
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                        .shadow(color: (item.colors.last ?? TeacherDashboardPalette.blue).opacity(0.24), radius: 10, x: 0, y: 7)

                    Spacer()

                    if let badge = item.badge {
                        Text(badge)
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(TeacherDashboardPalette.emerald, in: Capsule())
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    Text(item.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 164, alignment: .leading)
            .padding(18)
            .background(
                LinearGradient(colors: item.backgroundColors, startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 22)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.07), radius: 11, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var announcementsPage: some View {
        VStack(alignment: .leading, spacing: 24) {
            announcementsHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            announcementsStatsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            announcementClassFilter
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.14)

            VStack(spacing: 14) {
                ForEach(Array(filteredAnnouncements.enumerated()), id: \.element.id) { index, announcement in
                    announcementCard(announcement)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(response: 0.48, dampingFraction: 0.84).delay(Double(index) * 0.06), value: selectedAnnouncementClass)
                }
            }
            .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.20)
        }
    }

    private var announcementsHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 14) {
                announcementBackButton
                announcementHeaderTitle
                Spacer(minLength: 12)
                createAnnouncementButton
            }

            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    announcementBackButton
                    announcementHeaderTitle
                    Spacer()
                }
                createAnnouncementButton
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var announcementBackButton: some View {
        Button {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                activeMoreSection = nil
            }
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 42, height: 42)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var announcementHeaderTitle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Announcements")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.74)

            Text("Post updates, pin important notes, and track class views.")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }

    private var createAnnouncementButton: some View {
        Button {
            beginCreatingAnnouncement()
        } label: {
            Label("CREATE ANNOUNCEMENT", systemImage: "plus")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: 280)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: TeacherDashboardPalette.emerald.opacity(0.22), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var announcementsStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
            ForEach(Array(announcementStats.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 12) {
                    Text(stat.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(stat.value)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)
                }
                .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
                .padding(18)
                .background(stat.color.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(stat.color.opacity(0.18), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.05), radius: 9, x: 0, y: 6)
                .transition(.scale(scale: 0.94).combined(with: .opacity))
                .animation(.spring(response: 0.40, dampingFraction: 0.82).delay(Double(index) * 0.05), value: announcements)
            }
        }
    }

    private var announcementClassFilter: some View {
        Menu {
            ForEach(TeacherDashboardData.announcementClasses, id: \.self) { className in
                Button(className) {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                        selectedAnnouncementClass = className
                    }
                }
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)

                Text(selectedAnnouncementClass)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: 320)
            .frame(height: 52)
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private func announcementCard(_ announcement: TeacherAnnouncementItem) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Text(announcement.title)
                    .font(.title3.weight(.black))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                Spacer(minLength: 8)

                if announcement.pinned {
                    Label("PINNED", systemImage: "pin.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(TeacherDashboardPalette.emerald)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(TeacherDashboardPalette.emerald.opacity(0.12), in: Capsule())
                        .transition(.scale.combined(with: .opacity))
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    announcementMetaChip(announcement.className, symbol: "person.3.fill")
                    announcementMetaChip(announcement.date, symbol: "calendar")
                    announcementMetaChip("\(announcement.views) views", symbol: "eye.fill")
                }

                VStack(alignment: .leading, spacing: 10) {
                    announcementMetaChip(announcement.className, symbol: "person.3.fill")
                    announcementMetaChip(announcement.date, symbol: "calendar")
                    announcementMetaChip("\(announcement.views) views", symbol: "eye.fill")
                }
            }

            Text(announcement.content)
                .font(.body.weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            HStack(spacing: 10) {
                announcementActionButton(title: "EDIT", symbol: "pencil", color: TeacherDashboardPalette.blue) {
                    beginEditingAnnouncement(announcement)
                }

                announcementActionButton(title: "DELETE", symbol: "trash", color: .red) {
                    deleteAnnouncement(announcement)
                }
            }
        }
        .padding(20)
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 18))
        .overlay(alignment: .leading) {
            if announcement.pinned {
                Rectangle()
                    .fill(TeacherDashboardPalette.emerald)
                    .frame(width: 4)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.07), radius: 11, x: 0, y: 7)
    }

    private func announcementMetaChip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.bold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 9))
    }

    private func announcementActionButton(title: String, symbol: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.black))
                .foregroundStyle(color)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.18), lineWidth: 1)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var filteredAnnouncements: [TeacherAnnouncementItem] {
        if selectedAnnouncementClass == "All Classes" {
            return announcements
        }

        return announcements.filter { $0.className == selectedAnnouncementClass }
    }

    private var announcementStats: [TeacherAnnouncementStat] {
        let totalViews = announcements.reduce(0) { $0 + $1.views }
        let pinned = announcements.filter(\.pinned).count

        return [
            TeacherAnnouncementStat(label: "Total Announcements", value: "\(announcements.count)", color: .primary),
            TeacherAnnouncementStat(label: "Pinned", value: "\(pinned)", color: TeacherDashboardPalette.emerald),
            TeacherAnnouncementStat(label: "Total Views", value: totalViews.formatted(), color: TeacherDashboardPalette.blue),
            TeacherAnnouncementStat(label: "This Week", value: "\(announcements.count)", color: TeacherDashboardPalette.amber)
        ]
    }

    private var createAnnouncementSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Image(systemName: editingAnnouncement == nil ? "megaphone.fill" : "pencil")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(TeacherDashboardPalette.emerald)
                            .frame(width: 58, height: 58)
                            .background(TeacherDashboardPalette.emerald.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(editingAnnouncement == nil ? "Create Announcement" : "Edit Announcement")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Publish an update to one class or every class.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        announcementTextField(title: "Title", text: $announcementTitleDraft, symbol: "textformat")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Target Class")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            Menu {
                                ForEach(TeacherDashboardData.announcementTargetClasses, id: \.self) { className in
                                    Button(className) {
                                        announcementClassDraft = className
                                    }
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "person.3.fill")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(TeacherDashboardPalette.blue)
                                        .frame(width: 30, height: 30)
                                        .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

                                    Text(announcementClassDraft)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 14)
                                .frame(height: 52)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Message")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            TextEditor(text: $announcementMessageDraft)
                                .font(.subheadline.weight(.medium))
                                .frame(minHeight: 150)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                                }
                        }

                        Toggle(isOn: $isAnnouncementPinnedDraft) {
                            Label("Pin this announcement", systemImage: "pin.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                        }
                        .tint(TeacherDashboardPalette.emerald)
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        publishAnnouncement()
                    } label: {
                        Label(editingAnnouncement == nil ? "PUBLISH" : "SAVE CHANGES", systemImage: "plus")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: canPublishAnnouncement ? [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald] : [Color.secondary.opacity(0.45), Color.secondary.opacity(0.35)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                    .disabled(!canPublishAnnouncement)
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        isCreateAnnouncementSheetPresented = false
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func announcementTextField(title: String, text: Binding<String>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 30, height: 30)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

                TextField("Enter announcement \(title.lowercased())", text: text)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.sentences)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private var canPublishAnnouncement: Bool {
        !announcementTitleDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !announcementMessageDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func beginCreatingAnnouncement() {
        editingAnnouncement = nil
        announcementTitleDraft = ""
        announcementClassDraft = "All classes"
        announcementMessageDraft = ""
        isAnnouncementPinnedDraft = false
        isCreateAnnouncementSheetPresented = true
    }

    private func beginEditingAnnouncement(_ announcement: TeacherAnnouncementItem) {
        editingAnnouncement = announcement
        announcementTitleDraft = announcement.title
        announcementClassDraft = announcement.className
        announcementMessageDraft = announcement.content
        isAnnouncementPinnedDraft = announcement.pinned
        isCreateAnnouncementSheetPresented = true
    }

    private func publishAnnouncement() {
        guard canPublishAnnouncement else { return }

        let title = announcementTitleDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = announcementMessageDraft.trimmingCharacters(in: .whitespacesAndNewlines)

        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
            if let editingAnnouncement,
               let index = announcements.firstIndex(where: { $0.id == editingAnnouncement.id }) {
                announcements[index].title = title
                announcements[index].className = announcementClassDraft
                announcements[index].content = content
                announcements[index].pinned = isAnnouncementPinnedDraft
            } else {
                let nextID = (announcements.map(\.id).max() ?? 0) + 1
                announcements.insert(
                    TeacherAnnouncementItem(
                        id: nextID,
                        title: title,
                        className: announcementClassDraft,
                        date: formattedAnnouncementDate(Date()),
                        views: 0,
                        content: content,
                        pinned: isAnnouncementPinnedDraft
                    ),
                    at: 0
                )
            }

            isCreateAnnouncementSheetPresented = false
        }
    }

    private func deleteAnnouncement(_ announcement: TeacherAnnouncementItem) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            announcements.removeAll { $0.id == announcement.id }
        }
    }

    private func formattedAnnouncementDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }

    private var helpPage: some View {
        VStack(alignment: .leading, spacing: 28) {
            helpSupportBanner
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            helpFAQSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            helpTopicsSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)

            quickLinksSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.24)
        }
    }

    private var helpSupportBanner: some View {
        VStack(spacing: 22) {
            HStack(spacing: 18) {
                helpBackButton
                helpSupportCopy
                Spacer()
            }

            HStack {
                Spacer()
                openTicketButton
                Spacer()
            }
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: TeacherDashboardPalette.blueDeep.opacity(0.24), radius: 16, x: 0, y: 9)
    }

    private var helpBackButton: some View {
        Button {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                activeMoreSection = nil
            }
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.16), in: Circle())
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var helpSupportCopy: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Need Help?")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.74)

            Text("Our support team is here to assist you.")
                .font(.title3.weight(.medium))
                .foregroundStyle(.white.opacity(0.78))
                .lineLimit(2)
        }
    }

    private var openTicketButton: some View {
        Button {
            helpTicketSubject = ""
            helpTicketDetails = ""
            isHelpTicketSheetPresented = true
        } label: {
            Label("OPEN TICKET", systemImage: "questionmark.circle.fill")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(maxWidth: 240)
                .padding(.horizontal, 22)
                .padding(.vertical, 15)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 18)
                )
                .shadow(color: TeacherDashboardPalette.emerald.opacity(0.28), radius: 13, x: 0, y: 8)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var helpFAQSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Frequently Asked Questions")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            VStack(spacing: 12) {
                ForEach(Array(TeacherDashboardData.helpFAQs.enumerated()), id: \.element.id) { index, faq in
                    helpFAQRow(faq)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(response: 0.46, dampingFraction: 0.84).delay(Double(index) * 0.04), value: openHelpFAQID)
                }
            }
        }
    }

    private func helpFAQRow(_ faq: TeacherHelpFAQ) -> some View {
        let isOpen = openHelpFAQID == faq.id

        return VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                    openHelpFAQID = isOpen ? -1 : faq.id
                }
            } label: {
                HStack(spacing: 14) {
                    Text(faq.question)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 18, weight: .black))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isOpen ? 0 : 0))
                }
                .padding(18)
                .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: isOpen ? 16 : 18))
                .overlay {
                    RoundedRectangle(cornerRadius: isOpen ? 16 : 18)
                        .stroke(isOpen ? Color.primary.opacity(0.55) : TeacherDashboardPalette.stroke, lineWidth: isOpen ? 2 : 1)
                }
            }
            .buttonStyle(TeacherScaleButtonStyle())

            if isOpen {
                Text(faq.answer)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(TeacherDashboardPalette.card)
                    .overlay {
                        RoundedRectangle(cornerRadius: 0)
                            .stroke(Color.primary.opacity(0.55), lineWidth: 2)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var helpTopicsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Help Topics")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                ForEach(Array(TeacherDashboardData.helpTopics.enumerated()), id: \.element.id) { index, topic in
                    helpTopicCard(topic)
                        .transition(.scale(scale: 0.94).combined(with: .opacity))
                        .animation(.spring(response: 0.44, dampingFraction: 0.82).delay(Double(index) * 0.05), value: activeMoreSection)
                }
            }
        }
    }

    private func helpTopicCard(_ topic: TeacherHelpTopic) -> some View {
        Button {
            selectedHelpTopic = topic
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: topic.symbol)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(topic.color)
                    .frame(width: 76, height: 76)
                    .background(topic.backgroundColor, in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 8) {
                    Text(topic.title)
                        .font(.title3.weight(.black))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text(topic.description)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }

                Label("Learn more", systemImage: "arrow.right")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(TeacherDashboardPalette.blue)
            }
            .frame(maxWidth: .infinity, minHeight: 250, alignment: .leading)
            .padding(22)
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1.5)
            }
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func helpTopicLearnMoreSheet(_ topic: TeacherHelpTopic) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Image(systemName: topic.symbol)
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(topic.color)
                            .frame(width: 58, height: 58)
                            .background(topic.backgroundColor, in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(topic.title)
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.78)
                            Text(topic.description)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(topic.details)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 18))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                        }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("What to do")
                            .font(.caption.weight(.black))
                            .textCase(.uppercase)
                            .foregroundStyle(.secondary)

                        ForEach(Array(topic.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(.white)
                                    .frame(width: 28, height: 28)
                                    .background(topic.color, in: Circle())

                                Text(step)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)

                                Spacer()
                            }
                            .padding(14)
                            .background(topic.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 15))
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        selectedHelpTopic = nil
                    } label: {
                        Text("DONE")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        selectedHelpTopic = nil
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private var quickLinksSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Quick Links")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(.primary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 12)], spacing: 12) {
                ForEach(Array(TeacherDashboardData.quickLinks.enumerated()), id: \.element.id) { index, link in
                    quickLinkRow(link)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.40, dampingFraction: 0.84).delay(Double(index) * 0.04), value: activeMoreSection)
                }
            }
        }
        .padding(22)
        .dashboardCard(cornerRadius: 22)
    }

    private func quickLinkRow(_ link: TeacherQuickLink) -> some View {
        Button {
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 17, weight: .black))
                    .foregroundStyle(link.featured ? .primary : TeacherDashboardPalette.blue)

                Text(link.label)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(link.featured ? .primary : TeacherDashboardPalette.blue)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(link.featured ? TeacherDashboardPalette.card : Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(link.featured ? Color.primary.opacity(0.55) : TeacherDashboardPalette.stroke, lineWidth: link.featured ? 2 : 1)
            }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var helpTicketSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(TeacherDashboardPalette.blue)
                            .frame(width: 58, height: 58)
                            .background(TeacherDashboardPalette.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Open Ticket")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Send a support request to the technical team.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        helpTicketField(title: "Subject", text: $helpTicketSubject, symbol: "text.bubble.fill")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Details")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            TextEditor(text: $helpTicketDetails)
                                .font(.subheadline.weight(.medium))
                                .frame(minHeight: 150)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                                }
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                            isHelpTicketSheetPresented = false
                        }
                    } label: {
                        Label("SUBMIT TICKET", systemImage: "paperplane.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        isHelpTicketSheetPresented = false
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func helpTicketField(title: String, text: Binding<String>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 30, height: 30)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

                TextField(title, text: text)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.sentences)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private var profilePage: some View {
        VStack(alignment: .leading, spacing: 24) {
            profileHeaderSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            teacherProfileCard
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            personalInformationSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)

            teachingInformationSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.24)

            assignedClassroomsSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.32)

            weeklyScheduleProfileSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.40)

            accountSecuritySection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.48)
        }
    }

    private var profileHeaderSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                profileBackButton

                Text("My Profile")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer()
            }

            HStack {
                Spacer()
                profileEditButton
                Spacer()
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var profileBackButton: some View {
        Button {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                activeMoreSection = nil
            }
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 42, height: 42)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var profileEditButton: some View {
        Button {
            beginEditingTeacherProfile()
        } label: {
            Label("EDIT PROFILE", systemImage: "pencil")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 13)
                .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: TeacherDashboardPalette.blue.opacity(0.18), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var teacherProfileCard: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 22) {
                profileAvatar(size: 96)
                profileCardContent
            }

            VStack(alignment: .leading, spacing: 20) {
                profileAvatar(size: 92)
                profileCardContent
            }
        }
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private var profileCardContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(teacherProfileName)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                HStack(spacing: 8) {
                    profileSubjectPill("English")
                    profileSubjectPill("Mathematics")
                }

                Text("Teacher ID: TCH-2024-0156")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text("Active")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(TeacherDashboardPalette.emerald, in: Capsule())
                    .scaleEffect(1.0)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 14)], spacing: 14) {
                profileMiniStat(label: "Total Classes", value: "3")
                profileMiniStat(label: "Total Students", value: "128")
                profileMiniStat(label: "Experience", value: "8 years")
                profileRatingStat
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func profileSubjectPill(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.black))
            .foregroundStyle(TeacherDashboardPalette.emerald)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(TeacherDashboardPalette.emerald.opacity(0.12), in: Capsule())
    }

    private func profileMiniStat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.black))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var profileRatingStat: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Rating")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { index in
                    Image(systemName: "star.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(TeacherDashboardPalette.amber)
                        .transition(.scale.combined(with: .opacity))
                        .animation(.spring(response: 0.35, dampingFraction: 0.78).delay(Double(index) * 0.04), value: activeMoreSection)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var personalInformationSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Personal Information")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 24)], spacing: 24) {
                profileDetailField(label: "Full Name", value: "Sarah Marie Johnson")
                profileDetailField(label: "Email Address", value: teacherProfileEmail)
                profileDetailField(label: "Phone Number", value: "+234 801 234 5678")
                profileDetailField(label: "Date of Birth", value: "March 15, 1988")
                profileDetailField(label: "Gender", value: "Female")
                profileDetailField(label: "Nationality", value: "Nigerian")
            }

            profileDetailField(label: "City/Location", value: "Lagos, Nigeria")
        }
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private func profileDetailField(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
            Rectangle()
                .fill(TeacherDashboardPalette.stroke)
                .frame(height: 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var teachingInformationSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Teaching Information")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            VStack(alignment: .leading, spacing: 12) {
                Text("Subjects Taught")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    profileSubjectPill("English Language")
                    profileSubjectPill("Mathematics")
                }
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 24)], spacing: 24) {
                profileDetailField(label: "Qualification", value: "M.A. in Education, B.A. in English")
                profileDetailField(label: "Teaching Level", value: "Secondary")
                profileDetailField(label: "Languages of Instruction", value: "English, Yoruba")
                profileDetailField(label: "Years of Experience", value: "8 years")
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Bio / About")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text("Passionate educator with 8 years of experience in teaching English and Mathematics. Committed to creating engaging learning environments that inspire students to reach their full potential. Specialized in curriculum development and student-centered teaching methods.")
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
            }
        }
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private var accountSecuritySection: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Account & Security")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            VStack(spacing: 0) {
                profileSecurityRow(title: "Email", value: "s.....h@waliin.edu", actionTitle: "Change")
                profileSectionDivider
                profileSecurityRow(title: "Password", value: "Last changed 3 months ago", actionTitle: "Change Password")
                profileSectionDivider
                profileSecurityRow(title: "Last Login", value: "April 16, 2026 at 9:30 AM", actionTitle: nil)
                profileSectionDivider
                profileSecurityRow(title: "Account Created", value: "January 5, 2024", actionTitle: nil)
                profileSectionDivider
                twoFactorRow
            }
        }
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private func profileSecurityRow(title: String, value: String, actionTitle: String?) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.primary)
                Text(value)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let actionTitle {
                Button(actionTitle) {
                }
                .font(.subheadline.weight(.black))
                .foregroundStyle(TeacherDashboardPalette.blue)
            }
        }
        .padding(.vertical, 16)
    }

    private var twoFactorRow: some View {
        HStack(spacing: 14) {
            Image(systemName: "shield.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("Two-Factor Authentication")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.primary)
                Text("Add an extra layer of security")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: $isTeacherTwoFactorEnabled)
                .labelsHidden()
                .tint(TeacherDashboardPalette.emerald)
        }
        .padding(.vertical, 16)
    }

    private var profileSectionDivider: some View {
        Rectangle()
            .fill(TeacherDashboardPalette.stroke)
            .frame(height: 1)
    }

    private var weeklyScheduleProfileSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("My Schedule This Week")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(Array(TeacherDashboardData.profileScheduleDays.enumerated()), id: \.element) { dayIndex, day in
                    HStack(alignment: .top, spacing: 14) {
                        Text(day)
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(.secondary)
                            .frame(width: 42, alignment: .leading)

                        let dayClasses = TeacherDashboardData.profileScheduleClasses.filter { $0.day == dayIndex }

                        if dayClasses.isEmpty {
                            Text("-")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.secondary)
                        } else {
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 8) {
                                    ForEach(dayClasses) { classItem in
                                        profileScheduleChip(classItem)
                                    }
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(dayClasses) { classItem in
                                        profileScheduleChip(classItem)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .animation(.spring(response: 0.36, dampingFraction: 0.84).delay(Double(dayIndex) * 0.04), value: activeMoreSection)
                }
            }
        }
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private func profileScheduleChip(_ classItem: TeacherProfileScheduleClass) -> some View {
        Text(classItem.name)
            .font(.caption.weight(.black))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(classItem.color, in: RoundedRectangle(cornerRadius: 9))
    }

    private var assignedClassroomsSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("My Assigned Classrooms")
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(Array(TeacherDashboardData.profileClassrooms.enumerated()), id: \.element.id) { index, classroom in
                    assignedClassroomRow(classroom)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.05), value: activeMoreSection)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .dashboardCard(cornerRadius: 24)
    }

    private func assignedClassroomRow(_ classroom: TeacherProfileClassroom) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 18) {
                assignedClassroomCopy(classroom)
                Spacer()
                assignedClassroomStatsAndButton(classroom)
            }

            VStack(alignment: .leading, spacing: 18) {
                assignedClassroomCopy(classroom)
                assignedClassroomStatsAndButton(classroom)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(TeacherDashboardPalette.blue.opacity(0.12), lineWidth: 1.5)
        }
    }

    private func assignedClassroomCopy(_ classroom: TeacherProfileClassroom) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(classroom.name)
                .font(.title3.weight(.black))
                .foregroundStyle(.primary)
                .lineLimit(2)

            Label(classroom.days, systemImage: "calendar")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            Label(classroom.time, systemImage: "clock")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func assignedClassroomStatsAndButton(_ classroom: TeacherProfileClassroom) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .trailing, spacing: 3) {
                Text("Students")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(classroom.students)
                    .font(.title2.weight(.black))
                    .foregroundStyle(.primary)
            }

            Button {
            } label: {
                Label("VIEW CLASS", systemImage: "eye.fill")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
    }

    private var profileHero: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top, spacing: 14) {
                Button {
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                        activeMoreSection = nil
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.16), in: Circle())
                }
                .buttonStyle(TeacherScaleButtonStyle())

                Spacer()

                Button {
                    beginEditingTeacherProfile()
                } label: {
                    Label("EDIT PROFILE", systemImage: "pencil")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.16), in: Capsule())
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 20) {
                    profileAvatar(size: 92)
                    profileHeroCopy
                    Spacer()
                    profileStatusPill
                }

                VStack(alignment: .leading, spacing: 18) {
                    profileAvatar(size: 82)
                    profileHeroCopy
                    profileStatusPill
                }
            }
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [TeacherDashboardPalette.indigo, TeacherDashboardPalette.blueDeep],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: TeacherDashboardPalette.blueDeep.opacity(0.25), radius: 18, x: 0, y: 10)
    }

    private var profileHeroCopy: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(teacherProfileName)
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.74)

            Text(teacherProfileTitle)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white.opacity(0.78))

            Text(teacherProfileBio)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(3)
        }
    }

    private var profileStatusPill: some View {
        Label("Active Teacher", systemImage: "checkmark.seal.fill")
            .font(.caption.weight(.black))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(TeacherDashboardPalette.emerald.opacity(0.90), in: Capsule())
    }

    private func profileAvatar(size: CGFloat) -> some View {
        Text(profileInitials)
            .font(.system(size: size * 0.30, weight: .black, design: .rounded))
            .foregroundStyle(TeacherDashboardPalette.blueDeep)
            .frame(width: size, height: size)
            .background(
                LinearGradient(
                    colors: [TeacherDashboardPalette.emeraldSoft, .white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Circle()
            )
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.55), lineWidth: 3)
            }
            .shadow(color: .black.opacity(0.18), radius: 12, x: 0, y: 8)
    }

    private var profileInitials: String {
        let initials = teacherProfileName
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()

        return initials.isEmpty ? "SJ" : initials
    }

    private var profileMetricsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
            ForEach(Array(TeacherDashboardData.profileMetrics.enumerated()), id: \.element.id) { index, metric in
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: metric.symbol)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(metric.color, in: RoundedRectangle(cornerRadius: 13))

                    Text(metric.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(metric.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(metric.color)
                }
                .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
                .padding(18)
                .background(metric.color.opacity(0.09), in: RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(metric.color.opacity(0.18), lineWidth: 1)
                }
                .transition(.scale(scale: 0.94).combined(with: .opacity))
                .animation(.spring(response: 0.42, dampingFraction: 0.82).delay(Double(index) * 0.05), value: activeMoreSection)
            }
        }
    }

    private var profileInformationSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Profile Details")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(.primary)

            VStack(spacing: 12) {
                ForEach(profileInfoItems) { item in
                    profileInfoRow(item)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Teaching Summary")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.primary)

                Text("Manages English Level 1A, English Level 1C, and Math Level 2B support sessions. Uses assignments, materials, attendance, and announcements to keep classes organized.")
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
            }
            .padding(18)
            .background(TeacherDashboardPalette.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
        }
        .padding(22)
        .dashboardCard(cornerRadius: 22)
    }

    private var profilePreferencesSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Account")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(.primary)

            VStack(spacing: 12) {
                ForEach(Array(TeacherDashboardData.profileSettings.enumerated()), id: \.element.id) { index, setting in
                    profileSettingRow(setting)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.40, dampingFraction: 0.84).delay(Double(index) * 0.04), value: activeMoreSection)
                }
            }
        }
        .padding(22)
        .dashboardCard(cornerRadius: 22)
    }

    private var profileInfoItems: [TeacherProfileInfoItem] {
        [
            TeacherProfileInfoItem(label: "Email", value: teacherProfileEmail, symbol: "envelope.fill"),
            TeacherProfileInfoItem(label: "Phone", value: teacherProfilePhone, symbol: "phone.fill"),
            TeacherProfileInfoItem(label: "Location", value: teacherProfileLocation, symbol: "location.fill"),
            TeacherProfileInfoItem(label: "Department", value: "Languages and Foundation Studies", symbol: "building.2.fill")
        ]
    }

    private func profileInfoRow(_ item: TeacherProfileInfoItem) -> some View {
        HStack(spacing: 13) {
            Image(systemName: item.symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 42, height: 42)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(item.label)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)
                Text(item.value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }

            Spacer()
        }
        .padding(14)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 16))
    }

    private func profileSettingRow(_ setting: TeacherProfileSetting) -> some View {
        Button {
        } label: {
            HStack(spacing: 13) {
                Image(systemName: setting.symbol)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(setting.color)
                    .frame(width: 42, height: 42)
                    .background(setting.color.opacity(0.11), in: Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(setting.title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(.primary)
                    Text(setting.subtitle)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var editTeacherProfileSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        profileAvatar(size: 58)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Edit Profile")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Update the details shown on your teacher profile.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        profileEditField(title: "Name", text: $profileNameDraft, symbol: "person.fill")
                        profileEditField(title: "Title", text: $profileTitleDraft, symbol: "graduationcap.fill")
                        profileEditField(title: "Email", text: $profileEmailDraft, symbol: "envelope.fill")
                        profileEditField(title: "Phone", text: $profilePhoneDraft, symbol: "phone.fill")
                        profileEditField(title: "Location", text: $profileLocationDraft, symbol: "location.fill")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bio")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            TextEditor(text: $profileBioDraft)
                                .font(.subheadline.weight(.medium))
                                .frame(minHeight: 120)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                                }
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        saveTeacherProfile()
                    } label: {
                        Label("SAVE PROFILE", systemImage: "checkmark.circle.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        isEditTeacherProfileSheetPresented = false
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func profileEditField(title: String, text: Binding<String>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 30, height: 30)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

                TextField(title, text: text)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.words)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private func beginEditingTeacherProfile() {
        profileNameDraft = teacherProfileName
        profileTitleDraft = teacherProfileTitle
        profileEmailDraft = teacherProfileEmail
        profilePhoneDraft = teacherProfilePhone
        profileLocationDraft = teacherProfileLocation
        profileBioDraft = teacherProfileBio
        isEditTeacherProfileSheetPresented = true
    }

    private func saveTeacherProfile() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            teacherProfileName = profileNameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfileName : profileNameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            teacherProfileTitle = profileTitleDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfileTitle : profileTitleDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            teacherProfileEmail = profileEmailDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfileEmail : profileEmailDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            teacherProfilePhone = profilePhoneDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfilePhone : profilePhoneDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            teacherProfileLocation = profileLocationDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfileLocation : profileLocationDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            teacherProfileBio = profileBioDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? teacherProfileBio : profileBioDraft.trimmingCharacters(in: .whitespacesAndNewlines)
            isEditTeacherProfileSheetPresented = false
        }
    }

    private var schedulePage: some View {
        VStack(alignment: .leading, spacing: 24) {
            scheduleHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            scheduleStatsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            weeklyCalendarSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)

            upcomingSessionsSection
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.24)
        }
    }

    private var scheduleHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                scheduleTitle
                Spacer(minLength: 12)
                setAvailabilityButton
            }

            VStack(alignment: .leading, spacing: 18) {
                scheduleTitle
                setAvailabilityButton
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var scheduleTitle: some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                    activeMoreSection = nil
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 42, height: 42)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
            }
            .buttonStyle(TeacherScaleButtonStyle())

            VStack(alignment: .leading, spacing: 6) {
                Text("Schedule")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text("Week of April 16 - April 22, 2026")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var setAvailabilityButton: some View {
        Button {
            isAvailabilitySheetPresented = true
        } label: {
            Label("SET AVAILABILITY", systemImage: "calendar.badge.plus")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(minWidth: 210, maxWidth: .infinity)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: TeacherDashboardPalette.blue.opacity(0.22), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var scheduleStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 14)], spacing: 14) {
            ForEach(Array(TeacherDashboardData.scheduleStats.enumerated()), id: \.element.id) { index, stat in
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(stat.label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                        Text(stat.value)
                            .font(.system(size: 31, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                    }

                    Spacer()

                    Image(systemName: stat.symbol)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(stat.color)
                        .frame(width: 42, height: 42)
                        .background(stat.color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                }
                .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
                .padding(18)
                .dashboardCard(cornerRadius: 18)
                .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.04), value: activeMoreSection)
            }
        }
    }

    private var upcomingSessionsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Upcoming Sessions")
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(Array(TeacherDashboardData.scheduleSessions.enumerated()), id: \.element.id) { index, session in
                    scheduleSessionCard(session)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(response: 0.44, dampingFraction: 0.84).delay(Double(index) * 0.05), value: activeMoreSection)
                }
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 24)
    }

    private func scheduleSessionCard(_ session: TeacherScheduleSession) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                scheduleSessionDetails(session)
                Spacer(minLength: 12)
                joinSessionButton
            }

            VStack(alignment: .leading, spacing: 16) {
                scheduleSessionDetails(session)
                joinSessionButton
            }
        }
        .padding(16)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
        }
    }

    private func scheduleSessionDetails(_ session: TeacherScheduleSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(session.date)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(session.time)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
            }

            Text(session.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)

            if let fallback = session.fallback {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(TeacherDashboardPalette.emerald)
                    Text("Fallback:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(fallback)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(TeacherDashboardPalette.blue)
                    Button("Edit") {
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 8)
                }
            } else {
                Button {
                } label: {
                    Label(session.action ?? "Add fallback meeting link", systemImage: "link")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var joinSessionButton: some View {
        Button {
            startLessonCall()
        } label: {
            Label("JOIN", systemImage: "play.fill")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .frame(minWidth: 118)
                .padding(.vertical, 13)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var weeklyCalendarSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Weekly Calendar")
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)

            ScrollView(.horizontal, showsIndicators: true) {
                VStack(spacing: 0) {
                    weeklyCalendarHeader

                    ForEach(TeacherDashboardData.calendarHours, id: \.self) { hour in
                        HStack(spacing: 0) {
                            Text(scheduleHourLabel(hour))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .frame(width: 82, alignment: .trailing)
                                .frame(minHeight: 88, alignment: .topTrailing)
                                .padding(.top, 12)
                                .padding(.trailing, 10)

                            ForEach(Array(TeacherDashboardData.calendarDays.enumerated()), id: \.offset) { dayIndex, _ in
                                calendarSlot(dayIndex: dayIndex, hour: hour)
                            }
                        }
                    }
                }
                .frame(minWidth: 780, alignment: .leading)
            }
        }
        .padding(20)
        .dashboardCard(cornerRadius: 24)
    }

    private var weeklyCalendarHeader: some View {
        HStack(spacing: 0) {
            Color.clear
                .frame(width: 82, height: 44)

            ForEach(TeacherDashboardData.calendarDays, id: \.self) { day in
                Text(day)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .frame(width: 138, height: 44)
            }
        }
    }

    private func calendarSlot(dayIndex: Int, hour: Int) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Color.clear)
                .frame(width: 138, height: 88)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(TeacherDashboardPalette.stroke)
                        .frame(height: 1)
                }
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(TeacherDashboardPalette.stroke)
                        .frame(width: 1)
                }

            ForEach(calendarBlocks(dayIndex: dayIndex, hour: hour)) { block in
                VStack(alignment: .leading, spacing: 4) {
                    Text(block.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(block.batch)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.84))
                        .lineLimit(1)
                }
                .padding(10)
                .frame(width: 122, height: max(64, CGFloat(block.duration) * 78), alignment: .center)
                .background(block.color, in: RoundedRectangle(cornerRadius: 13))
                .shadow(color: block.color.opacity(0.22), radius: 8, x: 0, y: 5)
                .padding(8)
                .transition(.scale(scale: 0.92).combined(with: .opacity))
                .animation(.spring(response: 0.42, dampingFraction: 0.80).delay(Double(block.id) * 0.03), value: activeMoreSection)
            }
        }
    }

    private func calendarBlocks(dayIndex: Int, hour: Int) -> [TeacherCalendarBlock] {
        TeacherDashboardData.calendarBlocks.filter { $0.day == dayIndex && $0.startHour == hour }
    }

    private func scheduleHourLabel(_ hour: Int) -> String {
        if hour == 12 {
            return "12:00 PM"
        } else if hour > 12 {
            return "\(hour - 12):00 PM"
        }
        return "\(hour):00 AM"
    }

    private var availabilitySheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Set Availability")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                        Text("Choose when you are available for classes this week.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 12) {
                        availabilityRow(title: "Week", value: "April 16 - April 22, 2026", symbol: "calendar")
                        availabilityRow(title: "Teaching Days", value: "Monday, Tuesday, Wednesday", symbol: "calendar.badge.clock")
                        availabilityRow(title: "Time Window", value: "10:00 AM - 5:30 PM", symbol: "clock.fill")
                        availabilityRow(title: "Meeting Preference", value: "Zoom, Google Meet", symbol: "video.fill")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Options")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 10)], spacing: 10) {
                            availabilityChip("Weekdays")
                            availabilityChip("Mornings")
                            availabilityChip("Afternoons")
                            availabilityChip("No conflicts")
                        }
                    }
                    .padding(16)
                    .dashboardCard(cornerRadius: 18)

                    Button {
                        isAvailabilitySheetPresented = false
                    } label: {
                        Text("SAVE AVAILABILITY")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(20)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        isAvailabilitySheetPresented = false
                    }
                }
            }
        }
    }

    private func availabilityRow(title: String, value: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 38, height: 38)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            Spacer()
        }
        .padding(16)
        .dashboardCard(cornerRadius: 18)
    }

    private func availabilityChip(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(TeacherDashboardPalette.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(TeacherDashboardPalette.blue.opacity(0.08), in: Capsule())
    }

    private var materialsPage: some View {
        VStack(alignment: .leading, spacing: 24) {
            materialsHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            materialFilters
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            if filteredMaterials.isEmpty {
                emptyMaterialsState
                    .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                    ForEach(Array(filteredMaterials.enumerated()), id: \.element.id) { index, material in
                        materialCard(material)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(
                                .spring(response: 0.46, dampingFraction: 0.84).delay(Double(index) * 0.05),
                                value: selectedMaterialClassFilter
                            )
                            .animation(
                                .spring(response: 0.46, dampingFraction: 0.84).delay(Double(index) * 0.05),
                                value: selectedMaterialTypeFilter
                            )
                    }
                }
            }
        }
    }

    private var materialsHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                materialsTitle
                Spacer(minLength: 12)
                uploadMaterialsButton
            }

            VStack(alignment: .leading, spacing: 18) {
                materialsTitle
                uploadMaterialsButton
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var materialsTitle: some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                    activeMoreSection = nil
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 42, height: 42)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
            }
            .buttonStyle(TeacherScaleButtonStyle())

            VStack(alignment: .leading, spacing: 6) {
                Text("Materials")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text("Upload, organize, and manage class resources.")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var uploadMaterialsButton: some View {
        Button {
            isUploadMaterialsSheetPresented = true
        } label: {
            Label("UPLOAD MATERIALS", systemImage: "square.and.arrow.up")
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .frame(minWidth: 210, maxWidth: .infinity)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: TeacherDashboardPalette.emerald.opacity(0.22), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var materialFilters: some View {
        HStack(spacing: 12) {
            materialFilterMenu(
                title: selectedMaterialClassFilter.title,
                symbol: "book.fill"
            ) {
                ForEach(TeacherMaterialClassFilter.allCases) { filter in
                    Button(filter.title) {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                            selectedMaterialClassFilter = filter
                        }
                    }
                }
            }

            materialFilterMenu(
                title: selectedMaterialTypeFilter.title,
                symbol: selectedMaterialTypeFilter.symbol
            ) {
                ForEach(TeacherMaterialTypeFilter.allCases) { filter in
                    Button(filter.title) {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                            selectedMaterialTypeFilter = filter
                        }
                    }
                }
            }
        }
    }

    private func materialFilterMenu<Content: View>(title: String, symbol: String, @ViewBuilder content: () -> Content) -> some View {
        Menu {
            content()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: 280)
            .frame(height: 50)
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private var filteredMaterials: [TeacherMaterialItem] {
        TeacherDashboardData.materials.filter { material in
            let classMatches = selectedMaterialClassFilter == .all || material.className.contains(selectedMaterialClassFilter.matchText)
            let typeMatches = selectedMaterialTypeFilter == .all || material.type == selectedMaterialTypeFilter
            return classMatches && typeMatches
        }
    }

    private var emptyMaterialsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder.fill.badge.questionmark")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 68, height: 68)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
            Text("No materials found")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
            Text("Try changing the class or file type filters.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .dashboardCard(cornerRadius: 22)
    }

    private func materialCard(_ material: TeacherMaterialItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text(material.className)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text(material.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .padding(18)

            Divider()

            Image(systemName: material.type.symbol)
                .font(.system(size: 31, weight: .bold))
                .foregroundStyle(material.type.color)
                .frame(width: 64, height: 64)
                .background(material.type.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                .padding(18)

            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text(material.fileSize)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(material.date)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Label("\(material.downloads) downloads", systemImage: "arrow.down.circle.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .background(Color.primary.opacity(0.035))

            HStack(spacing: 8) {
                materialActionButton(title: "View", symbol: "eye.fill", color: TeacherDashboardPalette.blue)
                materialActionButton(title: "Edit", symbol: "pencil", color: TeacherDashboardPalette.blue) {
                    editingMaterial = material
                }
                Button {
                    deletingMaterial = material
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.red)
                        .frame(width: 44, height: 40)
                        .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.18), lineWidth: 1)
                        }
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }
            .padding(18)
        }
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 7)
    }

    private func materialActionButton(title: String, symbol: String, color: Color, action: @escaping () -> Void = {}) -> some View {
        Button {
            action()
        } label: {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var uploadMaterialsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Upload Materials")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                        Text("Share files, videos, audio, or images with a class.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 14) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(TeacherDashboardPalette.blue)
                            .scaleEffect(isMaterialDropActive ? 1.10 : 1)

                        VStack(spacing: 4) {
                            Text("Drag and drop files here")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)
                            Text("or")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                isMaterialDropActive.toggle()
                            }
                        } label: {
                            Text(isMaterialDropActive ? "2 FILES SELECTED" : "BROWSE FILES")
                                .font(.headline.weight(.black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 13)
                                .background(TeacherDashboardPalette.blue, in: Capsule())
                        }
                        .buttonStyle(TeacherScaleButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(28)
                    .background(TeacherDashboardPalette.blue.opacity(isMaterialDropActive ? 0.15 : 0.08), in: RoundedRectangle(cornerRadius: 22))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22)
                            .strokeBorder(
                                TeacherDashboardPalette.blue.opacity(0.45),
                                style: StrokeStyle(lineWidth: 2, dash: [7, 5])
                            )
                    }

                    VStack(spacing: 12) {
                        uploadField(title: "Class", value: "Select a class", symbol: "book.fill")
                        uploadField(title: "File Title", value: "Enter file title", symbol: "textformat")
                        uploadField(title: "Description", value: "Add a description (optional)", symbol: "text.alignleft")
                    }

                    Button {
                        isUploadMaterialsSheetPresented = false
                        isMaterialDropActive = false
                    } label: {
                        Label("UPLOAD", systemImage: "square.and.arrow.up")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(20)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        isUploadMaterialsSheetPresented = false
                        isMaterialDropActive = false
                    }
                }
            }
        }
    }

    private func uploadField(title: String, value: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .frame(width: 38, height: 38)
                .background(TeacherDashboardPalette.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary.opacity(value.hasPrefix("Enter") || value.hasPrefix("Add") || value.hasPrefix("Select") ? 0.48 : 1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            Spacer()

            if title == "Class" {
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .dashboardCard(cornerRadius: 18)
    }

    private var attendancePage: some View {
        VStack(alignment: .leading, spacing: 24) {
            attendanceHeader
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.00)

            attendanceStatsGrid
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.08)

            attendanceTable
                .teacherDashboardEntrance(isLoaded: isLoaded, delay: 0.16)
        }
    }

    private var attendanceHeader: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .center, spacing: 14) {
                Button {
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                        activeMoreSection = nil
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(TeacherDashboardPalette.blue)
                        .frame(width: 42, height: 42)
                        .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())
                }
                .buttonStyle(TeacherScaleButtonStyle())

                Text("Attendance")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer()
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    attendanceDateField
                    attendanceClassMenu
                }

                VStack(spacing: 12) {
                    attendanceDateField
                    attendanceClassMenu
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .dashboardCard(cornerRadius: 22)
    }

    private var attendanceDateField: some View {
        Button {
            openAttendanceDateFilter()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "calendar")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Filter date")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                    Text(attendanceDate)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 8)

                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: 260)
        .frame(height: 50)
        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var attendanceDateFilterSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(TeacherDashboardPalette.blue)
                            .frame(width: 58, height: 58)
                            .background(TeacherDashboardPalette.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Filter by Date")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Choose which attendance date to view.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Quick dates")
                            .font(.caption.weight(.black))
                            .textCase(.uppercase)
                            .foregroundStyle(.secondary)

                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 10) {
                                attendanceDateQuickButton("Today", date: Date())
                                attendanceDateQuickButton("Yesterday", date: attendanceRelativeDate(days: -1))
                                attendanceDateQuickButton("Last Week", date: attendanceRelativeDate(days: -7))
                            }

                            VStack(spacing: 10) {
                                attendanceDateQuickButton("Today", date: Date())
                                attendanceDateQuickButton("Yesterday", date: attendanceRelativeDate(days: -1))
                                attendanceDateQuickButton("Last Week", date: attendanceRelativeDate(days: -7))
                            }
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Calendar")
                            .font(.caption.weight(.black))
                            .textCase(.uppercase)
                            .foregroundStyle(.secondary)

                        DatePicker("Attendance date", selection: $attendanceFilterDate, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .labelsHidden()

                        HStack(spacing: 10) {
                            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(TeacherDashboardPalette.emerald)
                            Text("Selected: \(formattedAttendanceDate(attendanceFilterDate))")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                        .padding(14)
                        .background(TeacherDashboardPalette.emerald.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        applyAttendanceDateFilter()
                    } label: {
                        Label("APPLY FILTER", systemImage: "checkmark.circle.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        isAttendanceDateFilterSheetPresented = false
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func attendanceDateQuickButton(_ title: String, date: Date) -> some View {
        let isSelected = Calendar.current.isDate(attendanceFilterDate, inSameDayAs: date)

        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                attendanceFilterDate = date
            }
        } label: {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(isSelected ? .white : TeacherDashboardPalette.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(isSelected ? TeacherDashboardPalette.blue : TeacherDashboardPalette.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isSelected ? Color.clear : TeacherDashboardPalette.blue.opacity(0.18), lineWidth: 1)
                }
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private func openAttendanceDateFilter() {
        attendanceFilterDate = parsedAttendanceDate(attendanceDate) ?? Date()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            isAttendanceDateFilterSheetPresented = true
        }
    }

    private func applyAttendanceDateFilter() {
        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            attendanceDate = formattedAttendanceDate(attendanceFilterDate)
            isAttendanceDateFilterSheetPresented = false
        }
    }

    private func attendanceRelativeDate(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }

    private func formattedAttendanceDate(_ date: Date) -> String {
        attendanceDateFormatter().string(from: date)
    }

    private func parsedAttendanceDate(_ value: String) -> Date? {
        attendanceDateFormatter().date(from: value)
    }

    private func attendanceDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy"
        return formatter
    }

    private var attendanceClassMenu: some View {
        Menu {
            ForEach(TeacherDashboardData.attendanceClasses, id: \.self) { className in
                Button(className) {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                        selectedAttendanceClass = className
                    }
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(selectedAttendanceClass)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: 420)
            .frame(height: 50)
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private var attendanceStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
            ForEach(Array(attendanceStats.enumerated()), id: \.element.id) { index, stat in
                VStack(alignment: .leading, spacing: 10) {
                    Text(stat.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(stat.value)
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(stat.color)

                    if let progress = stat.progress {
                        ProgressView(value: progress)
                            .tint(stat.color)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
                .padding(18)
                .background(stat.color.opacity(0.10), in: RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(stat.color.opacity(0.22), lineWidth: 1)
                }
                .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.05), value: attendanceStudents)
            }
        }
    }

    private var attendanceStats: [TeacherAttendanceStat] {
        let present = attendanceStudents.filter { $0.status == .present }.count
        let absent = attendanceStudents.filter { $0.status == .absent }.count
        let late = attendanceStudents.filter { $0.status == .late }.count
        let rate = attendanceStudents.isEmpty ? 0 : Double(present) / Double(attendanceStudents.count)

        return [
            TeacherAttendanceStat(label: "Present", value: "\(present)", color: TeacherDashboardPalette.emerald, progress: nil),
            TeacherAttendanceStat(label: "Absent", value: "\(absent)", color: .red, progress: nil),
            TeacherAttendanceStat(label: "Late", value: "\(late)", color: TeacherDashboardPalette.amber, progress: nil),
            TeacherAttendanceStat(label: "Attendance Rate", value: "\(Int((rate * 100).rounded()))%", color: TeacherDashboardPalette.amber, progress: rate)
        ]
    }

    private var attendanceTable: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Student Attendance")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.primary)
                    Text("\(selectedAttendanceClass) - \(attendanceDate)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }

                Spacer()

                Label("\(attendanceStudents.count) students", systemImage: "person.3.fill")
                    .font(.caption.weight(.black))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Capsule())
            }
            .padding(18)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    attendanceTableHeader

                    ForEach(Array(attendanceStudents.enumerated()), id: \.element.id) { index, student in
                        attendanceStudentRow(student)
                            .background(index.isMultiple(of: 2) ? Color.primary.opacity(0.018) : Color.clear)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                            .animation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(index) * 0.04), value: attendanceStudents)

                        if student.id != attendanceStudents.last?.id {
                            Divider()
                                .padding(.horizontal, 14)
                        }
                    }
                }
                .frame(minWidth: 900, alignment: .leading)
            }

            VStack(spacing: 12) {
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                        isAttendanceSaveSheetPresented = true
                    }
                } label: {
                    Label("SAVE ATTENDANCE", systemImage: "checkmark.circle.fill")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }
            .padding(18)
            .background(Color.primary.opacity(0.035))
        }
        .dashboardCard(cornerRadius: 22)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var attendanceTableHeader: some View {
        HStack(spacing: 0) {
            attendanceHeaderCell("Student", width: 260, alignment: .leading)
            attendanceHeaderCell("Batch", width: 120, alignment: .leading)
            attendanceHeaderCell("Status", width: 130, alignment: .leading)
            attendanceHeaderCell("Join Time", width: 120, alignment: .leading)
            attendanceHeaderCell("Participation", width: 170, alignment: .leading)
            attendanceHeaderCell("Action", width: 100, alignment: .center)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(Color.primary.opacity(0.045))
    }

    private func attendanceStudentRow(_ student: TeacherAttendanceStudent) -> some View {
        HStack(spacing: 0) {
            attendanceStudentIdentity(student)
                .frame(width: 260, alignment: .leading)
            attendanceTextCell(student.batch, width: 120)
            attendanceStatusBadge(student.status)
                .frame(width: 130, alignment: .leading)
            attendanceTextCell(student.joinTime, width: 120)
            attendanceParticipationBadge(student.participation)
                .frame(width: 170, alignment: .leading)
            Button {
                beginEditingAttendance(student)
            } label: {
                Label("Edit", systemImage: "pencil")
                    .font(.caption.weight(.black))
                    .labelStyle(.titleAndIcon)
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Capsule())
            }
            .buttonStyle(TeacherScaleButtonStyle())
            .frame(width: 100, alignment: .center)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }

    private func attendanceHeaderCell(_ title: String, width: CGFloat, alignment: Alignment) -> some View {
        Text(title)
            .font(.caption.weight(.black))
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .frame(width: width, alignment: alignment)
    }

    private func attendanceTextCell(_ text: String, width: CGFloat) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.78)
            .frame(width: width, alignment: .leading)
    }

    private func attendanceStatusBadge(_ status: TeacherAttendanceStatus) -> some View {
        Label(status.shortTitle.uppercased(), systemImage: status.symbol)
            .font(.caption.weight(.black))
            .labelStyle(.titleAndIcon)
            .foregroundStyle(status.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(status.color.opacity(0.12), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(status.color.opacity(0.24), lineWidth: 1)
            }
    }

    private func attendanceParticipationBadge(_ participation: String) -> some View {
        let trimmedParticipation = participation.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedParticipation = trimmedParticipation.lowercased()
        let isActive = normalizedParticipation == "active"

        return Text(trimmedParticipation.isEmpty ? "-" : trimmedParticipation)
            .font(.caption.weight(.black))
            .foregroundStyle(isActive ? TeacherDashboardPalette.emerald : TeacherDashboardPalette.amber)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background((isActive ? TeacherDashboardPalette.emerald : TeacherDashboardPalette.amber).opacity(0.12), in: Capsule())
            .overlay {
                Capsule()
                    .stroke((isActive ? TeacherDashboardPalette.emerald : TeacherDashboardPalette.amber).opacity(0.24), lineWidth: 1)
            }
    }

    private var attendanceSaveSheet: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.emerald)
                    .frame(width: 58, height: 58)
                    .background(TeacherDashboardPalette.emerald.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Attendance Saved")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("\(selectedAttendanceClass) - \(attendanceDate)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 12)], spacing: 12) {
                ForEach(attendanceStats.prefix(3)) { stat in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(stat.label)
                            .font(.caption.weight(.black))
                            .foregroundStyle(.secondary)
                        Text(stat.value)
                            .font(.title2.weight(.black))
                            .foregroundStyle(stat.color)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(stat.color.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                }
            }

            Button {
                isAttendanceSaveSheetPresented = false
            } label: {
                Text("DONE")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(TeacherDashboardPalette.blue, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(TeacherScaleButtonStyle())
        }
        .padding(22)
        .background(TeacherDashboardPalette.background.ignoresSafeArea())
    }

    private func attendanceStudentIdentity(_ student: TeacherAttendanceStudent) -> some View {
        HStack(spacing: 12) {
            Text(student.initials)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(TeacherDashboardPalette.blue, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(student.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(student.initials)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func beginEditingAttendance(_ student: TeacherAttendanceStudent) {
        editedAttendanceName = student.name
        editedAttendanceBatch = student.batch
        editedAttendanceJoinTime = student.joinTime
        editedAttendanceParticipation = student.participation
        editedAttendanceStatus = student.status
        editingAttendanceStudent = student
    }

    private func saveAttendanceChanges(for student: TeacherAttendanceStudent) {
        let trimmedName = editedAttendanceName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBatch = editedAttendanceBatch.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedJoinTime = editedAttendanceJoinTime.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedParticipation = editedAttendanceParticipation.trimmingCharacters(in: .whitespacesAndNewlines)

        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            guard let index = attendanceStudents.firstIndex(where: { $0.id == student.id }) else { return }
            let savedName = trimmedName.isEmpty ? student.name : trimmedName
            attendanceStudents[index].initials = attendanceInitials(for: savedName)
            attendanceStudents[index].name = savedName
            attendanceStudents[index].batch = trimmedBatch.isEmpty ? student.batch : trimmedBatch
            attendanceStudents[index].status = editedAttendanceStatus
            attendanceStudents[index].joinTime = trimmedJoinTime.isEmpty ? student.joinTime : trimmedJoinTime
            attendanceStudents[index].participation = trimmedParticipation.isEmpty ? student.participation : trimmedParticipation
        }
        editingAttendanceStudent = nil
    }

    private func attendanceInitials(for name: String) -> String {
        let initials = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()

        return initials.isEmpty ? "ST" : initials
    }

    private func editAttendanceSheet(_ student: TeacherAttendanceStudent) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 14) {
                        Text(student.initials)
                            .font(.title3.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(TeacherDashboardPalette.blue, in: Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Edit Attendance")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Update this student's attendance row.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        attendanceEditField(title: "Student", text: $editedAttendanceName, symbol: "person.fill")
                        attendanceEditField(title: "Batch", text: $editedAttendanceBatch, symbol: "rectangle.3.group.fill")
                        attendanceEditField(title: "Join Time", text: $editedAttendanceJoinTime, symbol: "clock.fill")
                        attendanceEditField(title: "Participation", text: $editedAttendanceParticipation, symbol: "bolt.fill")

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Status")
                                .font(.caption.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 8) {
                                ForEach(TeacherAttendanceStatus.allCases) { status in
                                    Button {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                            editedAttendanceStatus = status
                                        }
                                    } label: {
                                        Label(status.shortTitle, systemImage: status.symbol)
                                            .font(.caption.weight(.black))
                                            .foregroundStyle(editedAttendanceStatus == status ? status.color : .secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 10)
                                            .frame(maxWidth: .infinity)
                                            .background(editedAttendanceStatus == status ? status.color.opacity(0.13) : Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(editedAttendanceStatus == status ? status.color.opacity(0.26) : TeacherDashboardPalette.stroke, lineWidth: 1)
                                            }
                                    }
                                    .buttonStyle(TeacherScaleButtonStyle())
                                }
                            }
                        }
                    }
                    .padding(18)
                    .dashboardCard(cornerRadius: 20)

                    Button {
                        saveAttendanceChanges(for: student)
                    } label: {
                        Label("SAVE CHANGES", systemImage: "checkmark.circle.fill")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(22)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        editingAttendanceStudent = nil
                    }
                    .font(.subheadline.weight(.bold))
                }
            }
        }
    }

    private func attendanceEditField(title: String, text: Binding<String>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(TeacherDashboardPalette.blue)
                    .frame(width: 30, height: 30)
                    .background(TeacherDashboardPalette.blue.opacity(0.10), in: Circle())

                TextField(title, text: text)
                    .font(.subheadline.weight(.semibold))
                    .textInputAutocapitalization(.words)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
        }
    }

    private func editMaterialSheet(_ material: TeacherMaterialItem) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Edit Material")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.primary)
                        Text("Update the material details shown to students.")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 14) {
                        Image(systemName: material.type.symbol)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(material.type.color)
                            .frame(width: 58, height: 58)
                            .background(material.type.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(material.title)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            Text("\(material.fileSize) - \(material.date)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(16)
                    .dashboardCard(cornerRadius: 18)

                    VStack(spacing: 12) {
                        uploadField(title: "Class", value: material.className, symbol: "book.fill")
                        uploadField(title: "File Title", value: material.title, symbol: "textformat")
                        uploadField(title: "File Type", value: material.type.title, symbol: material.type.symbol)
                        uploadField(title: "Description", value: "Shared class material", symbol: "text.alignleft")
                    }

                    Button {
                        editingMaterial = nil
                    } label: {
                        Text("SAVE CHANGES")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                    }
                    .buttonStyle(TeacherScaleButtonStyle())
                }
                .padding(20)
            }
            .background(TeacherDashboardPalette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        editingMaterial = nil
                    }
                }
            }
        }
    }

    private func deleteMaterialSheet(_ material: TeacherMaterialItem) -> some View {
        VStack(spacing: 18) {
            Image(systemName: "trash.fill")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.red)
                .frame(width: 68, height: 68)
                .background(Color.red.opacity(0.10), in: Circle())

            VStack(spacing: 6) {
                Text("Delete Material?")
                    .font(.title2.weight(.black))
                    .foregroundStyle(.primary)

                Text("This will remove \"\(material.title)\" from the class materials list.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 12) {
                Button {
                    deletingMaterial = nil
                } label: {
                    Text("CANCEL")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: 15))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(TeacherDashboardPalette.stroke, lineWidth: 1.5)
                        }
                }
                .buttonStyle(TeacherScaleButtonStyle())

                Button {
                    deletingMaterial = nil
                } label: {
                    Text("DELETE")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red, in: RoundedRectangle(cornerRadius: 15))
                }
                .buttonStyle(TeacherScaleButtonStyle())
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(TeacherDashboardPalette.background.ignoresSafeArea())
    }

    private func classCard(_ classItem: TeacherClassItem) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 18) {
                    classDetails(classItem)
                    Spacer(minLength: 12)
                    classAttendance(classItem)
                        .frame(width: 180)
                    startClassButton
                }

                VStack(alignment: .leading, spacing: 18) {
                    classDetails(classItem)
                    classAttendance(classItem)
                    startClassButton
                }
            }
        }
        .padding(18)
        .dashboardCard(cornerRadius: 22)
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 4)
                .fill(LinearGradient(colors: classItem.colors, startPoint: .top, endPoint: .bottom))
                .frame(width: 5)
                .padding(.vertical, 16)
        }
    }

    private func classDetails(_ classItem: TeacherClassItem) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(classItem.name)
                .font(.title3.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
            Text(classItem.professor)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(classItem.time)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Label("Fallback: \(classItem.fallback)", systemImage: "link")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(TeacherDashboardPalette.blue)
                .padding(.top, 4)
        }
    }

    private func classAttendance(_ classItem: TeacherClassItem) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(classItem.students)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(classItem.attendance))%")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: classItem.attendance / 100)
                .tint(classItem.colors.last ?? TeacherDashboardPalette.blue)
        }
    }

    private var startClassButton: some View {
        Button {
        } label: {
            Label("START", systemImage: "play.fill")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
                .frame(minWidth: 128)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16)
                )
        }
        .buttonStyle(TeacherScaleButtonStyle())
    }

    private var scheduleActivity: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Today's Schedule")
                    .font(.title3.weight(.bold))

                ForEach(TeacherDashboardData.scheduleItems) { item in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.name)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            Text(item.time)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(item.status)
                            .font(.caption.weight(.black))
                            .foregroundStyle(item.isLive ? .white : .secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(item.isLive ? TeacherDashboardPalette.emerald : Color.clear, in: Capsule())
                    }
                    .padding(12)
                    .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .sidePanel()

            VStack(alignment: .leading, spacing: 14) {
                Text("Recent Activity")
                    .font(.title3.weight(.bold))

                ForEach(TeacherDashboardData.activities) { activity in
                    HStack(spacing: 12) {
                        Image(systemName: activity.symbol)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(
                                LinearGradient(colors: activity.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 11)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(activity.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                            Text(activity.time)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(12)
                    .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .sidePanel()
        }
    }

    private var bottomNavigation: some View {
        HStack(spacing: 4) {
            ForEach(TeacherDashboardData.tabs) { item in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        activeTab = item
                        if item != .more {
                            activeMoreSection = nil
                        }
                        if item == .chat {
                            isChatRecording = false
                        }
                    }
                } label: {
                    VStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 20, weight: .bold))
                                .frame(height: 24)

                            if let badge = item.badge {
                                Text(badge)
                                    .font(.caption2.weight(.black))
                                    .foregroundStyle(.white)
                                    .frame(minWidth: 18, minHeight: 18)
                                    .background(TeacherDashboardPalette.emerald, in: Circle())
                                    .offset(x: 10, y: -7)
                            }
                        }

                        Text(item.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)

                        Capsule()
                            .fill(TeacherDashboardPalette.blue)
                            .frame(width: activeTab == item ? 30 : 0, height: 4)
                    }
                    .foregroundStyle(activeTab == item ? TeacherDashboardPalette.blue : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TeacherDashboardPalette.stroke)
                .frame(height: 1)
        }
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: -4)
    }
}

enum TeacherDashboardAppearance: String, CaseIterable, Identifiable {
    case light
    case dark
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        case .system:
            return "System"
        }
    }

    var symbol: String {
        switch self {
        case .light:
            return "sun.max.fill"
        case .dark:
            return "moon.fill"
        case .system:
            return "circle.lefthalf.filled"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
}

enum TeacherDashboardTab: String, CaseIterable, Identifiable {
    case home
    case classes
    case work
    case chat
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .classes:
            return "Classes"
        case .work:
            return "Work"
        case .chat:
            return "Chat"
        case .more:
            return "More"
        }
    }

    var symbol: String {
        switch self {
        case .home:
            return "house.fill"
        case .classes:
            return "book.fill"
        case .work:
            return "checkmark.square.fill"
        case .chat:
            return "message.fill"
        case .more:
            return "ellipsis"
        }
    }

    var badge: String? {
        switch self {
        case .classes:
            return "3"
        case .work:
            return "12"
        case .chat:
            return "8"
        default:
            return nil
        }
    }
}

enum TeacherLessonPanelTab {
    case chat
    case people

    var title: String {
        switch self {
        case .chat:
            return "Chat"
        case .people:
            return "People"
        }
    }
}

enum TeacherWhiteboardTool: String, CaseIterable, Identifiable {
    case pointer
    case pen
    case square
    case circle

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .pointer:
            return "cursorarrow"
        case .pen:
            return "pencil.tip"
        case .square:
            return "square"
        case .circle:
            return "circle"
        }
    }
}

struct TeacherLessonMessage: Identifiable, Equatable {
    let id: String
    let author: String
    let initials: String
    let content: String
    let timestamp: String
    let isTeacher: Bool
}

struct TeacherLessonPerson: Identifiable, Equatable {
    let id: String
    let name: String
    let initials: String
    let role: TeacherLessonRole
    var isMuted: Bool
    var isVideoOn: Bool
    var handRaised: Bool

    var shortName: String {
        name.components(separatedBy: " ").first ?? name
    }
}

enum TeacherLessonRole: Equatable {
    case teacher
    case student

    var title: String {
        switch self {
        case .teacher:
            return "Teacher"
        case .student:
            return "Student"
        }
    }
}

enum TeacherClassFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case archived

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All Classes"
        case .active:
            return "Active"
        case .archived:
            return "Archived"
        }
    }
}

enum TeacherAssignmentFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case grading
    case completed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .active:
            return "Active"
        case .grading:
            return "Grading"
        case .completed:
            return "Completed"
        }
    }
}

enum TeacherSubmissionFilter: String, CaseIterable, Identifiable {
    case all
    case pending
    case graded
    case late

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .pending:
            return "Pending"
        case .graded:
            return "Graded"
        case .late:
            return "Late"
        }
    }
}

struct TeacherDashboardAction: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]
    let backgroundColors: [Color]
    let destination: TeacherHomeActionDestination
}

enum TeacherHomeActionDestination {
    case createAssignment
    case uploadMaterials
    case announcements
}

struct TeacherDashboardStat: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let symbol: String
    let colors: [Color]
    let progress: Double?
}

struct TeacherClassItem: Identifiable {
    let id: Int
    let name: String
    let professor: String
    let time: String
    let fallback: String
    let students: String
    let attendance: Double
    let colors: [Color]
}

struct TeacherScheduleItem: Identifiable {
    let id = UUID()
    let name: String
    let time: String
    let status: String
    let isLive: Bool
}

struct TeacherActivityItem: Identifiable {
    let id = UUID()
    let title: String
    let time: String
    let symbol: String
    let colors: [Color]
}

struct TeacherManagedClassItem: Identifiable {
    let id: Int
    let title: String
    let subject: String
    let level: String
    let professor: String
    let schedule: String
    let fallback: String
    let enrolled: Int
    let capacity: Int
    let students: [String]
    let isActive: Bool

    var capacityProgress: Double {
        guard capacity > 0 else { return 0 }
        return Double(enrolled) / Double(capacity)
    }

    var capacityPercentage: Double {
        capacityProgress * 100
    }

    var capacityColor: Color {
        if capacityPercentage >= 95 {
            return Color(red: 0.90, green: 0.16, blue: 0.22)
        } else if capacityPercentage >= 85 {
            return TeacherDashboardPalette.orange
        } else {
            return TeacherDashboardPalette.emerald
        }
    }
}

struct TeacherClassAction: Identifiable {
    let id = UUID()
    let title: String
    let symbol: String
}

struct TeacherChatListItem: Identifiable {
    let id: Int
    let title: String
    let lastMessage: String
    let timestamp: String
    let unread: Int
}

struct TeacherChatDetail: Identifiable {
    let id: Int
    let title: String
    let students: String
    let pinned: String
    let voiceEnabled: Bool
}

struct TeacherMoreItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let badge: String?
    let destination: TeacherMoreSection?
    let colors: [Color]
    let backgroundColors: [Color]
}

enum TeacherMoreSection {
    case schedule
    case materials
    case attendance
    case announcements
    case help
    case profile
}

struct TeacherProfileMetric: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
    let color: Color
}

struct TeacherProfileInfoItem: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
}

struct TeacherProfileSetting: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let color: Color
}

struct TeacherProfileScheduleClass: Identifiable {
    let id = UUID()
    let day: Int
    let name: String
    let color: Color
}

struct TeacherProfileClassroom: Identifiable {
    let id = UUID()
    let name: String
    let days: String
    let time: String
    let students: String
}

struct TeacherHelpFAQ: Identifiable {
    let id: Int
    let question: String
    let answer: String
}

struct TeacherHelpTopic: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let details: String
    let steps: [String]
    let symbol: String
    let color: Color
    let backgroundColor: Color
}

struct TeacherQuickLink: Identifiable {
    let id = UUID()
    let label: String
    let featured: Bool
}

struct TeacherAnnouncementItem: Identifiable, Equatable {
    let id: Int
    var title: String
    var className: String
    var date: String
    var views: Int
    var content: String
    var pinned: Bool
}

struct TeacherAnnouncementStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color
}

struct TeacherAttendanceStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color
    let progress: Double?
}

struct TeacherAttendanceStudent: Identifiable, Equatable {
    let id: String
    var initials: String
    var name: String
    var batch: String
    var status: TeacherAttendanceStatus
    var joinTime: String
    var participation: String
    let notes: String?
}

enum TeacherAttendanceStatus: String, CaseIterable, Identifiable {
    case present
    case absent
    case late

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .present:
            return "Present"
        case .absent:
            return "Absent"
        case .late:
            return "Late"
        }
    }

    var symbol: String {
        switch self {
        case .present:
            return "checkmark"
        case .absent:
            return "xmark"
        case .late:
            return "clock.fill"
        }
    }

    var color: Color {
        switch self {
        case .present:
            return TeacherDashboardPalette.emerald
        case .absent:
            return .red
        case .late:
            return TeacherDashboardPalette.amber
        }
    }
}

enum TeacherMaterialClassFilter: String, CaseIterable, Identifiable {
    case all
    case english1A
    case english1C
    case math2B

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All Classes"
        case .english1A:
            return "English Level 1A"
        case .english1C:
            return "English Level 1C"
        case .math2B:
            return "Math Level 2B"
        }
    }

    var matchText: String {
        switch self {
        case .all:
            return ""
        case .english1A:
            return "English Level 1A"
        case .english1C:
            return "English Level 1C"
        case .math2B:
            return "Math Level 2B"
        }
    }
}

enum TeacherMaterialTypeFilter: String, CaseIterable, Identifiable {
    case all
    case document
    case video
    case audio
    case image

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All File Types"
        case .document:
            return "Documents"
        case .video:
            return "Videos"
        case .audio:
            return "Audio"
        case .image:
            return "Images"
        }
    }

    var symbol: String {
        switch self {
        case .all:
            return "doc.on.doc.fill"
        case .document:
            return "doc.text.fill"
        case .video:
            return "video.fill"
        case .audio:
            return "music.note"
        case .image:
            return "photo.fill"
        }
    }

    var color: Color {
        switch self {
        case .all:
            return TeacherDashboardPalette.blue
        case .document:
            return .red
        case .video:
            return TeacherDashboardPalette.blue
        case .audio:
            return TeacherDashboardPalette.orange
        case .image:
            return TeacherDashboardPalette.emerald
        }
    }
}

struct TeacherMaterialItem: Identifiable {
    let id: Int
    let title: String
    let className: String
    let fileSize: String
    let date: String
    let downloads: Int
    let type: TeacherMaterialTypeFilter
}

struct TeacherScheduleStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let symbol: String
    let color: Color
}

struct TeacherScheduleSession: Identifiable {
    let id: Int
    let date: String
    let time: String
    let title: String
    let fallback: String?
    let action: String?
}

struct TeacherCalendarBlock: Identifiable {
    let id: Int
    let title: String
    let batch: String
    let day: Int
    let startHour: Int
    let duration: Double
    let color: Color
}

struct TeacherAssignmentStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color
}

struct TeacherSubmissionStat: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color
}

struct TeacherStudentSubmission: Identifiable {
    let id: String
    let studentName: String
    let initials: String
    let status: TeacherStudentSubmissionStatus
    let submissionTime: String
    let grade: String?
    let action: TeacherSubmissionAction
}

enum TeacherStudentSubmissionStatus: String {
    case pending
    case graded
    case late

    var title: String { rawValue.uppercased() }

    var filter: TeacherSubmissionFilter {
        switch self {
        case .pending:
            return .pending
        case .graded:
            return .graded
        case .late:
            return .late
        }
    }

    var color: Color {
        switch self {
        case .pending:
            return TeacherDashboardPalette.amber
        case .graded:
            return TeacherDashboardPalette.emerald
        case .late:
            return .red
        }
    }
}

enum TeacherSubmissionAction {
    case grade
    case review

    var title: String {
        switch self {
        case .grade:
            return "GRADE"
        case .review:
            return "REVIEW"
        }
    }
}

struct TeacherNotSubmittedStudent: Identifiable {
    let id: String
    let name: String
    let initials: String
}

struct TeacherAssignmentItem: Identifiable {
    let id: Int
    let title: String
    let status: TeacherAssignmentStatus
    let className: String
    let batch: String
    let dueDate: String
    let daysLeft: Int
    let points: Int
    let submissionTypes: [TeacherSubmissionType]
    let submitted: Int
    let total: Int
    let percentage: Int

    var dueText: String {
        if daysLeft < 0 {
            return "Due: \(dueDate) (Overdue)"
        }
        return "Due: \(dueDate) (\(daysLeft) days left)"
    }

    var dueColor: Color {
        if daysLeft < 0 {
            return .red
        } else if daysLeft <= 2 {
            return TeacherDashboardPalette.orange
        }
        return TeacherDashboardPalette.emerald
    }

    var progressColor: Color {
        if percentage >= 75 {
            return TeacherDashboardPalette.blue
        } else if percentage >= 50 {
            return Color(red: 0.23, green: 0.48, blue: 0.96)
        }
        return Color(red: 0.38, green: 0.60, blue: 0.98)
    }
}

enum TeacherAssignmentStatus: String {
    case active = "ACTIVE"
    case grading = "GRADING"
    case completed = "COMPLETED"

    var title: String { rawValue }

    var foregroundColor: Color {
        switch self {
        case .active:
            return TeacherDashboardPalette.emerald
        case .grading:
            return TeacherDashboardPalette.amber
        case .completed:
            return .white
        }
    }

    var backgroundColor: Color {
        switch self {
        case .active:
            return TeacherDashboardPalette.emerald.opacity(0.14)
        case .grading:
            return TeacherDashboardPalette.amber.opacity(0.16)
        case .completed:
            return Color(red: 0.05, green: 0.13, blue: 0.30)
        }
    }
}

enum TeacherSubmissionType: String {
    case file = "File"
    case text = "Text"
    case voice = "Voice"
    case quiz = "Quiz"

    var title: String { rawValue }

    var symbol: String {
        switch self {
        case .file:
            return "doc.fill"
        case .text:
            return "text.bubble.fill"
        case .voice:
            return "mic.fill"
        case .quiz:
            return "checklist"
        }
    }
}

enum TeacherDashboardPalette {
    static let blue = Color(red: 0.15, green: 0.39, blue: 0.92)
    static let blueDeep = Color(red: 0.10, green: 0.27, blue: 0.70)
    static let blueSoft = Color(red: 0.82, green: 0.90, blue: 1.0)
    static let emerald = Color(red: 0.10, green: 0.72, blue: 0.45)
    static let emeraldSoft = Color(red: 0.23, green: 0.84, blue: 0.57)
    static let orange = Color(red: 0.95, green: 0.48, blue: 0.15)
    static let amber = Color(red: 0.95, green: 0.65, blue: 0.16)
    static let purple = Color(red: 0.49, green: 0.30, blue: 0.92)
    static let indigo = Color(red: 0.35, green: 0.38, blue: 0.90)

    static var background: LinearGradient {
        LinearGradient(
            colors: [
                Color(uiColor: .systemBackground),
                Color(uiColor: .secondarySystemBackground),
                blueSoft.opacity(0.36)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var card: Color {
        Color(uiColor: .secondarySystemGroupedBackground)
    }

    static var stroke: Color {
        Color.primary.opacity(0.08)
    }
}

enum TeacherDashboardData {
    static let teacherName = "Prof. Sarah Johnson"

    static let nextClass = TeacherClassItem(
        id: 1,
        name: "English Level 1A",
        professor: "Prof. Sarah Johnson",
        time: "10:00 AM - 11:30 AM",
        fallback: "Zoom Meeting",
        students: "45 students enrolled",
        attendance: 90,
        colors: [TeacherDashboardPalette.blue, TeacherDashboardPalette.blueDeep]
    )

    static let stats = [
        TeacherDashboardStat(
            title: "Total Students",
            value: "128",
            symbol: "person.3.fill",
            colors: [Color(red: 0.36, green: 0.56, blue: 0.98), TeacherDashboardPalette.blue],
            progress: nil
        ),
        TeacherDashboardStat(
            title: "Classes Today",
            value: "3",
            symbol: "book.fill",
            colors: [Color(red: 0.65, green: 0.42, blue: 0.98), TeacherDashboardPalette.purple],
            progress: nil
        ),
        TeacherDashboardStat(
            title: "Pending Submissions",
            value: "12",
            symbol: "checkmark.square.fill",
            colors: [Color(red: 0.42, green: 0.46, blue: 0.96), TeacherDashboardPalette.indigo],
            progress: nil
        ),
        TeacherDashboardStat(
            title: "Avg Attendance",
            value: "89%",
            symbol: "chart.line.uptrend.xyaxis",
            colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
            progress: 0.89
        )
    ]

    static let actions = [
        TeacherDashboardAction(
            title: "Create Assignment",
            subtitle: "Add new work for students",
            symbol: "plus",
            colors: [Color(red: 0.36, green: 0.56, blue: 0.98), TeacherDashboardPalette.blue],
            backgroundColors: [TeacherDashboardPalette.blueSoft.opacity(0.55), TeacherDashboardPalette.blueSoft.opacity(0.20)],
            destination: .createAssignment
        ),
        TeacherDashboardAction(
            title: "Upload Materials",
            subtitle: "Share resources with classes",
            symbol: "square.and.arrow.up",
            colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
            backgroundColors: [Color.green.opacity(0.16), Color.green.opacity(0.06)],
            destination: .uploadMaterials
        ),
        TeacherDashboardAction(
            title: "Send Announcement",
            subtitle: "Notify students",
            symbol: "bell.fill",
            colors: [TeacherDashboardPalette.orange, TeacherDashboardPalette.amber],
            backgroundColors: [Color.orange.opacity(0.18), Color.orange.opacity(0.06)],
            destination: .announcements
        )
    ]

    static let classes = [
        TeacherClassItem(
            id: 1,
            name: "English Level 1A Batch 1",
            professor: teacherName,
            time: "10:00 AM - 11:30 AM",
            fallback: "Zoom",
            students: "45 / 50",
            attendance: 90,
            colors: [TeacherDashboardPalette.orange, Color(red: 0.90, green: 0.29, blue: 0.12)]
        ),
        TeacherClassItem(
            id: 2,
            name: "Math Level 2B Batch 3",
            professor: teacherName,
            time: "2:00 PM - 3:30 PM",
            fallback: "Google Meet",
            students: "38 / 40",
            attendance: 95,
            colors: [Color(red: 0.95, green: 0.30, blue: 0.30), Color(red: 0.80, green: 0.13, blue: 0.24)]
        ),
        TeacherClassItem(
            id: 3,
            name: "English Level 1C Batch 2",
            professor: teacherName,
            time: "4:00 PM - 5:30 PM",
            fallback: "Google Meet",
            students: "42 / 50",
            attendance: 84,
            colors: [TeacherDashboardPalette.amber, TeacherDashboardPalette.orange]
        )
    ]

    static let scheduleItems = [
        TeacherScheduleItem(name: "English Level 1A", time: "10:00 AM", status: "LIVE", isLive: true),
        TeacherScheduleItem(name: "Math Level 2B", time: "2:00 PM", status: "Upcoming", isLive: false),
        TeacherScheduleItem(name: "English Level 1C", time: "4:00 PM", status: "Upcoming", isLive: false)
    ]

    static let activities = [
        TeacherActivityItem(
            title: "New submission from John Doe",
            time: "5 min ago",
            symbol: "doc.text.fill",
            colors: [Color(red: 0.36, green: 0.56, blue: 0.98), TeacherDashboardPalette.blue]
        ),
        TeacherActivityItem(
            title: "3 students joined Math 2B",
            time: "15 min ago",
            symbol: "person.3.fill",
            colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald]
        ),
        TeacherActivityItem(
            title: "Assignment submitted",
            time: "1 hour ago",
            symbol: "doc.text.fill",
            colors: [Color(red: 0.65, green: 0.42, blue: 0.98), TeacherDashboardPalette.purple]
        )
    ]

    static let lessonMessages = [
        TeacherLessonMessage(
            id: "1",
            author: "John Doe",
            initials: "JD",
            content: "Can you explain that again?",
            timestamp: "10:32 AM",
            isTeacher: false
        ),
        TeacherLessonMessage(
            id: "2",
            author: "Prof. Sarah Johnson",
            initials: "SJ",
            content: "Of course! Let me draw it on the whiteboard.",
            timestamp: "10:33 AM",
            isTeacher: true
        ),
        TeacherLessonMessage(
            id: "3",
            author: "Sarah Smith",
            initials: "SS",
            content: "Thank you!",
            timestamp: "10:34 AM",
            isTeacher: false
        )
    ]

    static let lessonPeople = [
        TeacherLessonPerson(id: "1", name: "Prof. Sarah Johnson", initials: "SJ", role: .teacher, isMuted: false, isVideoOn: true, handRaised: false),
        TeacherLessonPerson(id: "2", name: "John Doe", initials: "JD", role: .student, isMuted: false, isVideoOn: true, handRaised: false),
        TeacherLessonPerson(id: "3", name: "Sarah Smith", initials: "SS", role: .student, isMuted: true, isVideoOn: true, handRaised: false),
        TeacherLessonPerson(id: "4", name: "Mike Johnson", initials: "MJ", role: .student, isMuted: false, isVideoOn: true, handRaised: false),
        TeacherLessonPerson(id: "5", name: "Emily Brown", initials: "EB", role: .student, isMuted: false, isVideoOn: true, handRaised: true),
        TeacherLessonPerson(id: "6", name: "David Lee", initials: "DL", role: .student, isMuted: true, isVideoOn: false, handRaised: false)
    ]

    static let managedClasses = [
        TeacherManagedClassItem(
            id: 1,
            title: "English Level 1A Batch 1",
            subject: "English",
            level: "Level 1A",
            professor: teacherName,
            schedule: "Mon, Wed, Fri - 10:00 AM - 11:30 AM",
            fallback: "Zoom Meeting",
            enrolled: 45,
            capacity: 50,
            students: ["JD", "SS", "MJ", "EB", "DL", "LW"],
            isActive: true
        ),
        TeacherManagedClassItem(
            id: 2,
            title: "Math Level 2B Batch 3",
            subject: "Mathematics",
            level: "Level 2B",
            professor: teacherName,
            schedule: "Tue, Thu - 2:00 PM - 3:30 PM",
            fallback: "Google Meet",
            enrolled: 38,
            capacity: 40,
            students: ["JD", "SS", "MJ", "EB", "DL", "LW"],
            isActive: true
        ),
        TeacherManagedClassItem(
            id: 3,
            title: "English Level 1C Batch 2",
            subject: "English",
            level: "Level 1C",
            professor: teacherName,
            schedule: "Mon, Wed, Fri - 4:00 PM - 5:30 PM",
            fallback: "Microsoft Teams",
            enrolled: 42,
            capacity: 50,
            students: ["JD", "SS", "MJ", "EB", "DL", "LW"],
            isActive: true
        )
    ]

    static let classActions = [
        TeacherClassAction(title: "Materials", symbol: "square.and.arrow.up"),
        TeacherClassAction(title: "Assignment", symbol: "doc.text.fill"),
        TeacherClassAction(title: "Attendance", symbol: "person.3.fill"),
        TeacherClassAction(title: "Message", symbol: "message.fill")
    ]

    static let studentNames = [
        "JD": "John",
        "SS": "Sarah",
        "MJ": "Mike",
        "EB": "Emily",
        "DL": "David",
        "LW": "Lisa"
    ]

    static let chats = [
        TeacherChatListItem(
            id: 0,
            title: "English Level 1A Batch 1",
            lastMessage: "Thank you, Professor!",
            timestamp: "2m ago",
            unread: 3
        ),
        TeacherChatListItem(
            id: 1,
            title: "Math Level 2B Batch 3",
            lastMessage: "When is the exam?",
            timestamp: "15m ago",
            unread: 5
        ),
        TeacherChatListItem(
            id: 2,
            title: "English Level 1C Batch 2",
            lastMessage: "Got it, thanks!",
            timestamp: "1h ago",
            unread: 0
        )
    ]

    static let chatDetails = [
        TeacherChatDetail(
            id: 0,
            title: "English Level 1A Batch 1",
            students: "45 students",
            pinned: "Remember to submit your assignment by Friday",
            voiceEnabled: true
        ),
        TeacherChatDetail(
            id: 1,
            title: "Math Level 2B Batch 3",
            students: "38 students",
            pinned: "Final exam is next Tuesday",
            voiceEnabled: false
        ),
        TeacherChatDetail(
            id: 2,
            title: "English Level 1C Batch 2",
            students: "42 students",
            pinned: "Assignment due Friday",
            voiceEnabled: true
        )
    ]

    static let moreItems = [
        TeacherMoreItem(
            title: "Schedule",
            subtitle: "View weekly classes and live sessions",
            symbol: "calendar",
            badge: "3",
            destination: .schedule,
            colors: [Color(red: 0.36, green: 0.56, blue: 0.98), TeacherDashboardPalette.blue],
            backgroundColors: [TeacherDashboardPalette.blueSoft.opacity(0.48), TeacherDashboardPalette.blueSoft.opacity(0.14)]
        ),
        TeacherMoreItem(
            title: "Materials",
            subtitle: "Upload and manage class resources",
            symbol: "folder.fill",
            badge: nil,
            destination: .materials,
            colors: [TeacherDashboardPalette.emeraldSoft, TeacherDashboardPalette.emerald],
            backgroundColors: [Color.green.opacity(0.15), Color.green.opacity(0.05)]
        ),
        TeacherMoreItem(
            title: "Attendance",
            subtitle: "Track student attendance by class",
            symbol: "person.3.fill",
            badge: nil,
            destination: .attendance,
            colors: [Color(red: 0.65, green: 0.42, blue: 0.98), TeacherDashboardPalette.purple],
            backgroundColors: [TeacherDashboardPalette.purple.opacity(0.13), TeacherDashboardPalette.purple.opacity(0.04)]
        ),
        TeacherMoreItem(
            title: "Announcement",
            subtitle: "Send updates to students and groups",
            symbol: "megaphone.fill",
            badge: "New",
            destination: .announcements,
            colors: [TeacherDashboardPalette.orange, TeacherDashboardPalette.amber],
            backgroundColors: [Color.orange.opacity(0.16), Color.orange.opacity(0.05)]
        ),
        TeacherMoreItem(
            title: "Help",
            subtitle: "Get support and read common answers",
            symbol: "questionmark.circle.fill",
            badge: nil,
            destination: .help,
            colors: [Color(red: 0.34, green: 0.62, blue: 0.98), Color(red: 0.12, green: 0.43, blue: 0.86)],
            backgroundColors: [Color.cyan.opacity(0.13), Color.cyan.opacity(0.04)]
        ),
        TeacherMoreItem(
            title: "Profile",
            subtitle: "Manage your details and preferences",
            symbol: "person.crop.circle.fill",
            badge: nil,
            destination: .profile,
            colors: [TeacherDashboardPalette.indigo, TeacherDashboardPalette.blueDeep],
            backgroundColors: [TeacherDashboardPalette.indigo.opacity(0.13), TeacherDashboardPalette.indigo.opacity(0.04)]
        )
    ]

    static let announcementClasses = [
        "All Classes",
        "English Level 1A",
        "English Level 1C",
        "Math Level 2B"
    ]

    static let announcementTargetClasses = [
        "All classes",
        "English Level 1A",
        "English Level 1C",
        "Math Level 2B"
    ]

    static let announcements = [
        TeacherAnnouncementItem(
            id: 1,
            title: "Class Canceled - April 18",
            className: "English Level 1A",
            date: "Apr 15, 2026",
            views: 45,
            content: "Tomorrow's class is canceled due to a school event. We will resume on April 19.",
            pinned: true
        ),
        TeacherAnnouncementItem(
            id: 2,
            title: "Reading Material Available",
            className: "English Level 1C",
            date: "Apr 8, 2026",
            views: 42,
            content: "New reading materials for Unit 5 are now available in the Materials section.",
            pinned: false
        ),
        TeacherAnnouncementItem(
            id: 3,
            title: "Group Project Guidelines",
            className: "English Level 1A",
            date: "Apr 5, 2026",
            views: 45,
            content: "Guidelines for the upcoming group project have been posted. Please form groups of 3-4 students.",
            pinned: false
        ),
        TeacherAnnouncementItem(
            id: 4,
            title: "New Assignment Posted",
            className: "All classes",
            date: "Apr 14, 2026",
            views: 128,
            content: "A new essay assignment has been posted. Please check the Assignments section for details.",
            pinned: true
        ),
        TeacherAnnouncementItem(
            id: 5,
            title: "Exam Schedule Update",
            className: "Math Level 2B",
            date: "Apr 12, 2026",
            views: 38,
            content: "The midterm exam has been rescheduled to April 25. Please prepare accordingly.",
            pinned: false
        ),
        TeacherAnnouncementItem(
            id: 6,
            title: "Office Hours This Week",
            className: "All classes",
            date: "Apr 10, 2026",
            views: 92,
            content: "I will be available for office hours on Thursday 3-5 PM. Feel free to drop by for any questions.",
            pinned: false
        )
    ]

    static let helpFAQs = [
        TeacherHelpFAQ(
            id: 1,
            question: "How do I start a live class?",
            answer: "Click the green START CLASS button on your dashboard or in the schedule. Make sure your camera and microphone are enabled. The system will automatically mark attendance when students join."
        ),
        TeacherHelpFAQ(
            id: 2,
            question: "How do I upload materials for a specific class?",
            answer: "Go to the Materials section, tap Upload Materials, select your class from the dropdown, add a title and description, then upload your files. You can upload documents, videos, images, and audio files."
        ),
        TeacherHelpFAQ(
            id: 3,
            question: "How do I mark attendance?",
            answer: "Navigate to the Attendance page, select the date and class, review the student list, and mark each student as Present, Late, or Absent. Tap Save Attendance when done."
        ),
        TeacherHelpFAQ(
            id: 4,
            question: "How do I grade a student submission?",
            answer: "Go to Assignments, find the assignment with submissions, tap View Submissions, review each student's work, and enter your grade and feedback. Submit to notify the student."
        ),
        TeacherHelpFAQ(
            id: 5,
            question: "How do I send an announcement?",
            answer: "Tap Create Announcement on the Announcements page. Enter a title, select target classes, write your message, and optionally pin it for visibility. Tap Publish to send."
        )
    ]

    static let helpTopics = [
        TeacherHelpTopic(
            title: "Starting a Live Class",
            description: "Learn how to launch and manage live sessions",
            details: "Start live sessions from the dashboard or schedule. Before students join, confirm your camera, microphone, and fallback meeting link are ready.",
            steps: [
                "Open the dashboard or schedule and choose the class session.",
                "Tap START CLASS and allow camera and microphone permissions.",
                "Watch the roster as students join; attendance updates automatically."
            ],
            symbol: "play.fill",
            color: TeacherDashboardPalette.emerald,
            backgroundColor: TeacherDashboardPalette.emerald.opacity(0.12)
        ),
        TeacherHelpTopic(
            title: "Uploading Materials",
            description: "Share files and resources with students",
            details: "Materials can be shared by class and file type so students can find documents, video, images, and audio resources in one place.",
            steps: [
                "Go to More, then Materials.",
                "Tap Upload Materials and select the target class.",
                "Add the title, type, and file details, then save the material."
            ],
            symbol: "square.and.arrow.up",
            color: TeacherDashboardPalette.blue,
            backgroundColor: TeacherDashboardPalette.blue.opacity(0.10)
        ),
        TeacherHelpTopic(
            title: "Creating Assignments",
            description: "Set up tasks and collect submissions",
            details: "Assignments help you define the work, deadline, points, and accepted submission types before publishing to students.",
            steps: [
                "Open the Work tab and tap Create Assignment.",
                "Enter the title, class, due date, points, and submission types.",
                "Publish the assignment and monitor submissions from the assignment list."
            ],
            symbol: "doc.text.fill",
            color: TeacherDashboardPalette.amber,
            backgroundColor: TeacherDashboardPalette.amber.opacity(0.12)
        ),
        TeacherHelpTopic(
            title: "Taking Attendance",
            description: "Track student participation",
            details: "Use attendance to review join times, participation, and status for every student in a selected class and date.",
            steps: [
                "Open More, then Attendance.",
                "Filter by date and select the class.",
                "Edit any student row if needed, then tap Save Attendance."
            ],
            symbol: "person.3.fill",
            color: TeacherDashboardPalette.blue,
            backgroundColor: TeacherDashboardPalette.blue.opacity(0.10)
        ),
        TeacherHelpTopic(
            title: "Grading Submissions",
            description: "Review and grade student work",
            details: "Grading keeps feedback and scores connected to each assignment so students can see progress after review.",
            steps: [
                "Open the Work tab and find an assignment with pending submissions.",
                "Review the submitted work and add grade notes.",
                "Save the grade to notify the student."
            ],
            symbol: "pencil.tip",
            color: TeacherDashboardPalette.emerald,
            backgroundColor: TeacherDashboardPalette.emerald.opacity(0.12)
        ),
        TeacherHelpTopic(
            title: "Managing Classrooms",
            description: "Organize and monitor your classes",
            details: "Classroom management gives you a quick view of rosters, capacity, class schedule, fallback meeting links, and class-level actions.",
            steps: [
                "Open the Classes tab to view all assigned classrooms.",
                "Use class actions for materials, assignments, attendance, or messaging.",
                "Check capacity and roster previews before each session."
            ],
            symbol: "graduationcap.fill",
            color: TeacherDashboardPalette.purple,
            backgroundColor: TeacherDashboardPalette.purple.opacity(0.12)
        )
    ]

    static let quickLinks = [
        TeacherQuickLink(label: "Teacher Guidelines", featured: true),
        TeacherQuickLink(label: "Platform Tutorial Videos", featured: false),
        TeacherQuickLink(label: "Contact Technical Support", featured: false),
        TeacherQuickLink(label: "Report a Problem", featured: false),
        TeacherQuickLink(label: "Privacy Policy", featured: false),
        TeacherQuickLink(label: "Terms of Service", featured: false)
    ]

    static let profileMetrics = [
        TeacherProfileMetric(label: "Classes", value: "3", symbol: "book.fill", color: TeacherDashboardPalette.blue),
        TeacherProfileMetric(label: "Students", value: "128", symbol: "person.3.fill", color: TeacherDashboardPalette.emerald),
        TeacherProfileMetric(label: "Attendance", value: "89%", symbol: "chart.line.uptrend.xyaxis", color: TeacherDashboardPalette.amber),
        TeacherProfileMetric(label: "Submissions", value: "12", symbol: "doc.text.fill", color: TeacherDashboardPalette.purple)
    ]

    static let profileSettings = [
        TeacherProfileSetting(
            title: "Notification Preferences",
            subtitle: "Class reminders, submissions, and chat alerts",
            symbol: "bell.fill",
            color: TeacherDashboardPalette.blue
        ),
        TeacherProfileSetting(
            title: "Security",
            subtitle: "Password, sessions, and account protection",
            symbol: "lock.shield.fill",
            color: TeacherDashboardPalette.emerald
        ),
        TeacherProfileSetting(
            title: "Availability",
            subtitle: "Office hours and weekly teaching windows",
            symbol: "calendar.badge.clock",
            color: TeacherDashboardPalette.amber
        ),
        TeacherProfileSetting(
            title: "Teaching Preferences",
            subtitle: "Default classes, materials, and grading workflow",
            symbol: "slider.horizontal.3",
            color: TeacherDashboardPalette.purple
        )
    ]

    static let profileScheduleDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    static let profileScheduleClasses = [
        TeacherProfileScheduleClass(day: 0, name: "English 1A", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 1, name: "Math 2B", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 2, name: "English 1A", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 3, name: "Math 2B", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 4, name: "English 1A", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 0, name: "English 1C", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 2, name: "English 1C", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 4, name: "English 1C", color: TeacherDashboardPalette.blue),
        TeacherProfileScheduleClass(day: 3, name: "Tutorial", color: TeacherDashboardPalette.emerald)
    ]

    static let profileClassrooms = [
        TeacherProfileClassroom(
            name: "English Level 1A Batch 1",
            days: "Mon, Wed, Fri",
            time: "10:00 AM - 11:30 AM",
            students: "45/50"
        ),
        TeacherProfileClassroom(
            name: "Math Level 2B Batch 3",
            days: "Tue, Thu",
            time: "2:00 PM - 3:30 PM",
            students: "38/40"
        ),
        TeacherProfileClassroom(
            name: "English Level 1C Batch 2",
            days: "Mon, Wed, Fri",
            time: "4:00 PM - 5:30 PM",
            students: "42/50"
        )
    ]

    static let scheduleStats = [
        TeacherScheduleStat(label: "Classes This Week", value: "9", symbol: "book.fill", color: .secondary),
        TeacherScheduleStat(label: "Teaching Hours", value: "18", symbol: "clock.fill", color: TeacherDashboardPalette.blue),
        TeacherScheduleStat(label: "Today's Classes", value: "3", symbol: "person.3.fill", color: TeacherDashboardPalette.amber),
        TeacherScheduleStat(label: "Scheduling Conflicts", value: "0", symbol: "bolt.fill", color: TeacherDashboardPalette.emerald)
    ]

    static let scheduleSessions = [
        TeacherScheduleSession(
            id: 1,
            date: "Monday, Apr 17",
            time: "10:00 AM - 11:30 AM",
            title: "English Level 1A - Batch 1",
            fallback: "Zoom",
            action: nil
        ),
        TeacherScheduleSession(
            id: 2,
            date: "Monday, Apr 17",
            time: "4:00 PM - 5:30 PM",
            title: "English Level 1C - Batch 2",
            fallback: nil,
            action: "Add fallback meeting link"
        ),
        TeacherScheduleSession(
            id: 3,
            date: "Tuesday, Apr 18",
            time: "2:00 PM - 3:30 PM",
            title: "Math Level 2B - Batch 3",
            fallback: "Google Meet",
            action: nil
        ),
        TeacherScheduleSession(
            id: 4,
            date: "Wednesday, Apr 19",
            time: "10:00 AM - 11:30 AM",
            title: "English Level 1A - Batch 1",
            fallback: "Zoom",
            action: nil
        ),
        TeacherScheduleSession(
            id: 5,
            date: "Wednesday, Apr 19",
            time: "4:00 PM - 5:30 PM",
            title: "English Level 1C - Batch 2",
            fallback: nil,
            action: "Add fallback meeting link"
        )
    ]

    static let calendarDays = ["Mon", "Tue", "Wed", "Thu", "Fri"]
    static let calendarHours = Array(7...21)

    static let calendarBlocks = [
        TeacherCalendarBlock(id: 1, title: "English 1A", batch: "Batch 1", day: 0, startHour: 10, duration: 1.5, color: TeacherDashboardPalette.blue),
        TeacherCalendarBlock(id: 2, title: "English 1A", batch: "Batch 1", day: 2, startHour: 10, duration: 1.5, color: TeacherDashboardPalette.blueDeep),
        TeacherCalendarBlock(id: 3, title: "Math 2B", batch: "Batch 3", day: 1, startHour: 14, duration: 1.5, color: TeacherDashboardPalette.indigo),
        TeacherCalendarBlock(id: 4, title: "English 1C", batch: "Batch 2", day: 0, startHour: 16, duration: 1.5, color: TeacherDashboardPalette.blue),
        TeacherCalendarBlock(id: 5, title: "English 1C", batch: "Batch 2", day: 2, startHour: 16, duration: 1.5, color: TeacherDashboardPalette.blueDeep)
    ]

    static let materials = [
        TeacherMaterialItem(
            id: 1,
            title: "Introduction to English",
            className: "English Level 1A Batch 1",
            fileSize: "2.4 MB",
            date: "Apr 10, 2026",
            downloads: 45,
            type: .document
        ),
        TeacherMaterialItem(
            id: 2,
            title: "Lesson Notes and Concepts",
            className: "English Level 1A Batch 1",
            fileSize: "124 MB",
            date: "Apr 12, 2026",
            downloads: 42,
            type: .video
        ),
        TeacherMaterialItem(
            id: 3,
            title: "Mathematics Practice",
            className: "Math Level 2B Batch 3",
            fileSize: "1.8 MB",
            date: "Apr 14, 2026",
            downloads: 38,
            type: .document
        ),
        TeacherMaterialItem(
            id: 4,
            title: "Pronunciation Practice Audio",
            className: "English Level 1C Batch 2",
            fileSize: "5.2 MB",
            date: "Apr 15, 2026",
            downloads: 40,
            type: .audio
        ),
        TeacherMaterialItem(
            id: 5,
            title: "Diagrams and Illustrations",
            className: "Math Level 2B Batch 3",
            fileSize: "890 KB",
            date: "Apr 15, 2026",
            downloads: 35,
            type: .image
        ),
        TeacherMaterialItem(
            id: 6,
            title: "Essay Writing Guidelines",
            className: "English Level 1A Batch 1",
            fileSize: "1.2 MB",
            date: "Apr 16, 2026",
            downloads: 43,
            type: .document
        )
    ]

    static let attendanceClasses = [
        "English Level 1A Batch 1",
        "English Level 1C Batch 2",
        "Math Level 2B Batch 3"
    ]

    static let attendanceStudents = [
        TeacherAttendanceStudent(id: "1", initials: "JD", name: "John Doe", batch: "Batch 1", status: .present, joinTime: "10:02 AM", participation: "Active", notes: nil),
        TeacherAttendanceStudent(id: "2", initials: "SS", name: "Sarah Smith", batch: "Batch 1", status: .present, joinTime: "10:00 AM", participation: "Active", notes: nil),
        TeacherAttendanceStudent(id: "3", initials: "MJ", name: "Mike Johnson", batch: "Batch 1", status: .late, joinTime: "10:15 AM", participation: "Active", notes: nil),
        TeacherAttendanceStudent(id: "4", initials: "EB", name: "Emily Brown", batch: "Batch 1", status: .present, joinTime: "10:01 AM", participation: "Active", notes: nil),
        TeacherAttendanceStudent(id: "5", initials: "DL", name: "David Lee", batch: "Batch 1", status: .absent, joinTime: "-", participation: "Inactive", notes: nil),
        TeacherAttendanceStudent(id: "6", initials: "LW", name: "Lisa Wang", batch: "Batch 1", status: .present, joinTime: "10:05 AM", participation: "Active", notes: nil)
    ]

    static let assignmentStats = [
        TeacherAssignmentStat(label: "Total Assignments", value: "24", color: .secondary),
        TeacherAssignmentStat(label: "Active", value: "8", color: TeacherDashboardPalette.emerald),
        TeacherAssignmentStat(label: "Pending Grading", value: "12", color: TeacherDashboardPalette.amber),
        TeacherAssignmentStat(label: "Completed", value: "16", color: TeacherDashboardPalette.blue)
    ]

    static let submissionStats = [
        TeacherSubmissionStat(label: "Submitted", value: "18", color: .secondary),
        TeacherSubmissionStat(label: "Graded", value: "12", color: TeacherDashboardPalette.emerald),
        TeacherSubmissionStat(label: "Pending Review", value: "6", color: TeacherDashboardPalette.amber),
        TeacherSubmissionStat(label: "Late Submissions", value: "3", color: .red),
        TeacherSubmissionStat(label: "Average Grade", value: "78%", color: .primary)
    ]

    static let submissions = [
        TeacherStudentSubmission(id: "1", studentName: "John Doe", initials: "JD", status: .pending, submissionTime: "Apr 16, 10:32 AM", grade: nil, action: .grade),
        TeacherStudentSubmission(id: "2", studentName: "Sarah Smith", initials: "SS", status: .graded, submissionTime: "Apr 16, 9:15 AM", grade: "85/100", action: .review),
        TeacherStudentSubmission(id: "3", studentName: "Mike Johnson", initials: "MJ", status: .graded, submissionTime: "Apr 16, 8:45 AM", grade: "92/100", action: .review),
        TeacherStudentSubmission(id: "4", studentName: "Emily Brown", initials: "EB", status: .late, submissionTime: "Apr 17, 2:30 PM", grade: nil, action: .grade),
        TeacherStudentSubmission(id: "5", studentName: "David Lee", initials: "DL", status: .pending, submissionTime: "Apr 16, 11:20 AM", grade: nil, action: .grade),
        TeacherStudentSubmission(id: "6", studentName: "Lisa Wang", initials: "LW", status: .graded, submissionTime: "Apr 16, 7:50 AM", grade: "78/100", action: .review)
    ]

    static let notSubmittedStudents = [
        TeacherNotSubmittedStudent(id: "1", name: "Alex Chen", initials: "AC"),
        TeacherNotSubmittedStudent(id: "2", name: "James Wilson", initials: "JW"),
        TeacherNotSubmittedStudent(id: "3", name: "Maria Garcia", initials: "MG"),
        TeacherNotSubmittedStudent(id: "4", name: "Sophie Taylor", initials: "ST")
    ]

    static let assignments = [
        TeacherAssignmentItem(
            id: 1,
            title: "Essay: My Favorite Book",
            status: .active,
            className: "English 1A",
            batch: "Batch 1",
            dueDate: "2026-04-20",
            daysLeft: 4,
            points: 100,
            submissionTypes: [.file, .text],
            submitted: 32,
            total: 45,
            percentage: 71
        ),
        TeacherAssignmentItem(
            id: 2,
            title: "Math Problem Set 3",
            status: .grading,
            className: "Math 2B",
            batch: "Batch 3",
            dueDate: "2026-04-18",
            daysLeft: 2,
            points: 50,
            submissionTypes: [.file],
            submitted: 28,
            total: 38,
            percentage: 74
        ),
        TeacherAssignmentItem(
            id: 3,
            title: "Reading Comprehension",
            status: .active,
            className: "English 1A",
            batch: "Batch 1",
            dueDate: "2026-04-25",
            daysLeft: 9,
            points: 80,
            submissionTypes: [.text, .file],
            submitted: 12,
            total: 45,
            percentage: 27
        ),
        TeacherAssignmentItem(
            id: 4,
            title: "Algebra Equations",
            status: .active,
            className: "Math 2B",
            batch: "Batch 3",
            dueDate: "2026-04-19",
            daysLeft: 3,
            points: 60,
            submissionTypes: [.file],
            submitted: 30,
            total: 38,
            percentage: 79
        ),
        TeacherAssignmentItem(
            id: 5,
            title: "Pronunciation Practice",
            status: .grading,
            className: "English 1C",
            batch: "Batch 2",
            dueDate: "2026-04-17",
            daysLeft: 1,
            points: 30,
            submissionTypes: [.voice],
            submitted: 38,
            total: 42,
            percentage: 90
        ),
        TeacherAssignmentItem(
            id: 6,
            title: "Grammar Quiz",
            status: .completed,
            className: "English 1A",
            batch: "Batch 1",
            dueDate: "2026-04-15",
            daysLeft: -5,
            points: 20,
            submissionTypes: [.quiz],
            submitted: 45,
            total: 45,
            percentage: 100
        )
    ]

    static let tabs = TeacherDashboardTab.allCases
}

private extension View {
    func teacherDashboardEntrance(isLoaded: Bool, delay: Double) -> some View {
        self
            .opacity(isLoaded ? 1 : 0)
            .offset(y: isLoaded ? 0 : 24)
            .animation(.spring(response: 0.58, dampingFraction: 0.86).delay(delay), value: isLoaded)
    }

    func dashboardCard(cornerRadius: CGFloat) -> some View {
        self
            .background(TeacherDashboardPalette.card, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(TeacherDashboardPalette.stroke, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 7)
    }

    func sidePanel() -> some View {
        self
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dashboardCard(cornerRadius: 20)
    }
}

private extension TeacherClassItem {
    var timePrefix: String {
        time.components(separatedBy: " - ").first ?? time
    }
}

private struct TeacherScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

#Preview("Teachers Dashboard") {
    TeachersView()
}

#Preview("Teachers Dashboard Dark") {
    TeachersView()
        .preferredColorScheme(.dark)
}
