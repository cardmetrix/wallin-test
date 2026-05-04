//
//  ContentView.swift
//  test
//
//  Created by Mac OS on 4/28/26.
//

import SwiftUI
import UIKit
import PhotosUI

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var activeTab: DashboardTab = .home
    @State private var isGroupScreenPresented = false
    @State private var isPaymentScreenPresented = false
    @State private var isTutorScreenPresented = false
    @State private var isHelpScreenPresented = false
    @State private var isProfileScreenPresented = false
    @State private var activeMoreItemKind: MoreItemKind?
    @State private var isGroupExpanded = false
    @State private var expandedHelpQuestionID: String?
    @State private var isSupportTicketSheetPresented = false
    @State private var selectedSupportTicket: SupportTicket?
    @State private var supportTicketSubject = ""
    @State private var supportTicketDetails = ""
    @State private var isStudentIdentityOpen = true
    @State private var isPersonalInformationOpen = true
    @State private var isEnrollmentOpen = true
    @State private var isProfileScheduleOpen = true
    @State private var isProgressOpen = true
    @State private var isProfilePaymentOpen = true
    @State private var isAccountSecurityOpen = true
    @State private var isTwoFactorEnabled = false
    @State private var messageDraft = ""
    @State private var isRecording = false
    @State private var sentGroupMessages: [GroupChatMessage] = []
    @State private var selectedPaymentMethod: PaymentMethod = .card
    @State private var selectedTutorSessionType: TutorSessionType = .oneOnOne
    @State private var isPaymentProcessing = false
    @State private var bookingTutorID: Int?
    @State private var isCallViewPresented = false
    @State private var selectedJoinClassName = "Advanced Mathematics"
    @State private var selectedJoinClassTime = "2:00 PM - 3:30 PM"
    @State private var isCallMuted = false
    @State private var isCallVideoOn = true
    @State private var isCallHandRaised = false
    @State private var isVoiceRecording = false
    @State private var cardNumber = ""
    @State private var cardExpiry = ""
    @State private var cardCVV = ""
    @State private var telebirrPhone = ""
    @State private var paypalEmail = ""
    @State private var manualReference = ""
    @State private var selectedReceiptItem: PhotosPickerItem?
    @State private var receiptFileName: String?

    private let tabs = DashboardTab.allCases
    private let quickActions = QuickAction.sampleData
    private let activities = ActivityItem.sampleData
    private let lessons = LessonItem.sampleData
    private let scheduleItems = ScheduleItem.sampleData
    private let assignments = AssignmentItem.sampleData
    private let moreItems = MoreItem.sampleData
    private let groupMessages = GroupChatMessage.sampleData
    private let paymentMethods = PaymentMethod.allCases
    private let paymentHistory = PaymentHistoryItem.sampleData
    private let tutorSteps = TutorStep.sampleData
    private let tutors = TutorItem.sampleData
    private let upcomingTutorSessions = UpcomingTutorSession.sampleData
    private let helpCategories = HelpCategory.sampleData
    private let supportTickets = SupportTicket.sampleData
    private let commonQuestions = HelpQuestion.sampleData
    private var isDarkMode: Bool { colorScheme == .dark }
    private var visibleGroupMessages: [GroupChatMessage] { groupMessages + sentGroupMessages }
    private var isGroupChatActive: Bool { activeTab == .more && isGroupScreenPresented }

    var body: some View {
        ZStack {
            dashboardBackground

            VStack(spacing: 0) {
                header
                tabBar

                ScrollView(.vertical, showsIndicators: true) {
                    dashboardContent
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollBounceBehavior(.always, axes: .vertical)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if isGroupChatActive {
                        messageInputBar
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 10)
                            .background(.ultraThinMaterial)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.18), value: activeTab)
            .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isGroupScreenPresented)
            .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isPaymentScreenPresented)
            .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isTutorScreenPresented)
            .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isHelpScreenPresented)
            .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isProfileScreenPresented)
            .animation(.spring(response: 0.32, dampingFraction: 0.88), value: selectedPaymentMethod)
            .animation(.spring(response: 0.32, dampingFraction: 0.88), value: selectedTutorSessionType)
            .animation(.spring(response: 0.32, dampingFraction: 0.88), value: isGroupExpanded)

            if isCallViewPresented {
                callView
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                    .zIndex(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $isSupportTicketSheetPresented) {
            supportTicketSheet
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    @ViewBuilder
    private var dashboardContent: some View {
        VStack(alignment: .leading, spacing: 26) {
            if activeTab == .lessons {
                lessonsView
            } else if activeTab == .schedule {
                scheduleView
            } else if activeTab == .tasks {
                tasksView
            } else if activeTab == .more {
                if isPaymentScreenPresented {
                    paymentView
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else if isGroupScreenPresented {
                    groupChatView
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else if isTutorScreenPresented {
                    tutorView
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else if isHelpScreenPresented {
                    helpView
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else if isProfileScreenPresented {
                    profileView
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    moreView
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
            } else {
                liveClassCard
                quickActionsSection
                paymentAlert
                recentActivitySection
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 42)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var dashboardBackground: some View {
        LinearGradient(
            colors: isDarkMode
                ? [
                    Color(red: 0.01, green: 0.02, blue: 0.06),
                    Color(red: 0.03, green: 0.08, blue: 0.17),
                    Color(red: 0.04, green: 0.06, blue: 0.12)
                ]
                : [
                    Color(red: 0.96, green: 0.98, blue: 1.0),
                    Color(red: 0.90, green: 0.95, blue: 1.0),
                    Color(red: 0.97, green: 0.98, blue: 1.0)
                ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Text("AM")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(Color.dashboardIndigo)
                    .frame(width: 58, height: 58)
                    .background(
                        LinearGradient(
                            colors: [Color.dashboardEmeraldSoft, Color.dashboardEmerald],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Circle()
                    )
                    .shadow(color: .black.opacity(0.16), radius: 10, x: 0, y: 6)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back")
                        .font(.caption.weight(.bold))
                        .tracking(0.8)
                        .textCase(.uppercase)
                        .foregroundStyle(.white.opacity(0.66))
                    Text("Abena Mensah")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                }

                Spacer()

                HapticButton {
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .frame(width: 48, height: 48)

                        Circle()
                            .fill(Color.dashboardEmerald)
                            .frame(width: 12, height: 12)
                            .offset(x: -8, y: 8)
                    }
                }
                .buttonStyle(HeaderIconButtonStyle())
                .accessibilityLabel("Notifications")
            }

            HStack(spacing: 10) {
                headerInfoPill(icon: "star.fill", text: "Level 1")
                headerInfoPill(icon: "book.fill", text: "3 lessons")
                headerInfoPill(icon: "checkmark.circle.fill", text: "2 tasks")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 18)
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.14, green: 0.13, blue: 0.42), Color(red: 0.05, green: 0.05, blue: 0.20)]
                    : [Color.dashboardIndigo, Color(red: 0.24, green: 0.25, blue: 0.77)],
                startPoint: .leading,
                endPoint: .trailing
            )
            .ignoresSafeArea(edges: .top)
        )
        .shadow(color: .black.opacity(0.16), radius: 16, x: 0, y: 8)
    }

    private func headerInfoPill(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
            Text(text)
                .font(.caption.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .foregroundStyle(.white.opacity(0.88))
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.13), in: Capsule())
    }

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tabs) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 62)
        .background {
            VisualEffectBlur(style: isDarkMode ? .systemChromeMaterialDark : .systemChromeMaterialLight)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.primary.opacity(isDarkMode ? 0.18 : 0.10))
                        .frame(height: 1)
                }
        }
    }

    private func tabButton(_ tab: DashboardTab) -> some View {
        let isActive = activeTab == tab

        return HapticButton {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                activeTab = tab
                if tab != .more {
                    isGroupScreenPresented = false
                    isPaymentScreenPresented = false
                    isTutorScreenPresented = false
                    isHelpScreenPresented = false
                    isProfileScreenPresented = false
                }
            }
        } label: {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: tab.symbol)
                        .font(.system(size: 18, weight: .semibold))
                    Text(tab.title)
                        .font(.subheadline.weight(.semibold))

                    if let badge = tab.badge {
                        Text(badge)
                            .font(.caption2.weight(.black))
                            .foregroundStyle(.white)
                            .frame(minWidth: 22, minHeight: 22)
                            .background(Color.orange, in: Capsule())
                    }
                }
                .foregroundStyle(isActive ? Color.dashboardIndigo : Color.secondary)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color.dashboardIndigo, Color.dashboardEmerald],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 4)
                    .scaleEffect(x: isActive ? 1 : 0.001, anchor: .leading)
            }
            .padding(.horizontal, 10)
            .frame(height: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var liveClassCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.dashboardEmerald)
                    .frame(width: 11, height: 11)

                Text("LIVE NOW")
                    .font(.caption.weight(.black))
                    .tracking(1.8)
                    .foregroundStyle(Color.dashboardEmeraldSoft)
            }

            Text("Advanced Mathematics")
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.76)

            VStack(alignment: .leading, spacing: 12) {
                labelRow(symbol: "clock.fill", text: "Today 2:00 PM - 3:30 PM", color: .white.opacity(0.78))
                labelRow(symbol: "link", text: "Backup link available", color: .white.opacity(0.78))
            }

            HapticButton {
                presentCallView(
                    className: "Advanced Mathematics",
                    time: "2:00 PM - 3:30 PM"
                )
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "video.fill")
                        .font(.system(size: 22, weight: .bold))
                    Text("JOIN CLASS NOW")
                        .font(.headline.weight(.black))
                }
                .foregroundStyle(Color.dashboardIndigo)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(
                    LinearGradient(
                        colors: [Color.dashboardEmeraldSoft, Color.dashboardEmerald],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 18)
                )
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.12, green: 0.11, blue: 0.38), Color(red: 0.04, green: 0.05, blue: 0.20)]
                    : [Color(red: 0.28, green: 0.27, blue: 0.75), Color(red: 0.18, green: 0.20, blue: 0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.dashboardEmerald, lineWidth: 0)
        }
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.26), radius: 20, x: 0, y: 12)
    }

    private var lessonsView: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text("My Lessons")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Text("Level 1 · English")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 20) {
                ForEach(lessons) { lesson in
                    lessonCard(lesson)
                }
            }
        }
    }

    private func lessonCard(_ lesson: LessonItem) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            ZStack(alignment: .center) {
                HapticButton {
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.dashboardIndigo, Color(red: 0.18, green: 0.19, blue: 0.52)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 128, height: 128)
                            .shadow(color: Color.dashboardIndigo.opacity(0.30), radius: 14, x: 0, y: 10)

                        Image(systemName: "play.fill")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(.white)
                            .offset(x: 4)
                    }
                }
                .buttonStyle(PressScaleButtonStyle())

                VStack {
                    HStack(alignment: .top) {
                        if lesson.isNew {
                            HStack(spacing: 7) {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 7, height: 7)
                                Text("NEW")
                                    .font(.caption.weight(.black))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(Color.dashboardEmerald, in: Capsule())
                        }

                        Spacer()

                        if lesson.isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundStyle(Color.dashboardEmerald)
                                .background(.white, in: Circle())
                        }
                    }

                    Spacer()

                    HStack {
                        Spacer()
                        Text(lesson.duration)
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(isDarkMode ? 0.42 : 0.78), in: Capsule())
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 160)

            VStack(alignment: .leading, spacing: 9) {
                Text(lesson.title)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.76)

                Text(lesson.date)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            HapticButton {
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 21, weight: .bold))
                    Text(lesson.isCompleted ? "WATCH AGAIN" : "WATCH NOW")
                        .font(.headline.weight(.black))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: lesson.isCompleted
                            ? [Color.dashboardEmeraldSoft, Color.dashboardEmerald]
                            : [Color.dashboardIndigo, Color(red: 0.24, green: 0.25, blue: 0.77)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 18)
                )
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(22)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    lesson.isCompleted
                        ? Color.dashboardEmerald
                        : Color.primary.opacity(isDarkMode ? 0.12 : 0.10),
                    lineWidth: lesson.isCompleted ? 4 : 2
                )
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 13, x: 0, y: 8)
    }

    private var scheduleView: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text("Schedule")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            VStack(alignment: .leading, spacing: 16) {
                Text("This Week")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.primary)

                VStack(spacing: 16) {
                    ForEach(scheduleItems) { item in
                        scheduleRow(item)
                    }
                }
            }
        }
    }

    private func scheduleRow(_ item: ScheduleItem) -> some View {
        HStack(spacing: 16) {
            VStack(spacing: 5) {
                Text(item.day)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .tracking(0.8)
                Text(item.date)
                    .font(.system(size: 30, weight: .black, design: .rounded))
            }
            .foregroundStyle(item.isLive ? .white : .secondary)
            .frame(width: 70, height: 78)
            .background(
                LinearGradient(
                    colors: item.isLive
                        ? [Color.dashboardEmeraldSoft, Color.dashboardEmerald]
                        : [
                            isDarkMode ? Color(red: 0.18, green: 0.22, blue: 0.30) : Color(red: 0.90, green: 0.92, blue: 0.95),
                            isDarkMode ? Color(red: 0.14, green: 0.17, blue: 0.24) : Color(red: 0.84, green: 0.87, blue: 0.92)
                        ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 9, x: 0, y: 6)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                Text(item.time)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            if item.isLive {
                VStack(alignment: .trailing, spacing: 8) {
                    HStack(spacing: 7) {
                        Circle()
                            .fill(.white)
                            .frame(width: 7, height: 7)
                        Text("LIVE")
                            .font(.caption.weight(.black))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.dashboardEmerald, in: Capsule())

                    Circle()
                        .fill(Color.dashboardEmerald)
                        .frame(width: 12, height: 12)
                }
            } else if item.hasIndicator {
                Circle()
                    .fill(Color.dashboardEmerald)
                    .frame(width: 12, height: 12)
            }
        }
        .padding(18)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    item.isLive
                        ? Color.dashboardEmerald
                        : Color.primary.opacity(isDarkMode ? 0.12 : 0.10),
                    lineWidth: item.isLive ? 4 : 2
                )
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 12, x: 0, y: 7)
        .contentShape(RoundedRectangle(cornerRadius: 24))
        .onTapGesture {
            presentCallView(for: item)
        }
    }

    private func presentCallView(for item: ScheduleItem) {
        guard item.isLive else { return }
        presentCallView(className: item.title, time: item.time)
    }

    private func presentCallView(className: String, time: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedJoinClassName = className
        selectedJoinClassTime = time
        withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
            isCallViewPresented = true
        }
    }

    private func dismissCallView() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
            isCallViewPresented = false
            isVoiceRecording = false
        }
    }

    private var callView: some View {
        VStack(spacing: 0) {
            callHeader
            callVideoArea

            VStack(spacing: 16) {
                callControls
                voiceMessagePanel
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color(red: 0.15, green: 0.15, blue: 0.26))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.10, green: 0.10, blue: 0.18))
        .ignoresSafeArea()
    }

    private var callHeader: some View {
        HStack(spacing: 13) {
            HStack(spacing: 7) {
                ZStack {
                    Circle()
                        .fill(.red.opacity(0.28))
                        .frame(width: 20, height: 20)
                        .scaleEffect(isCallViewPresented ? 1.35 : 0.7)
                        .opacity(isCallViewPresented ? 0.25 : 0.7)
                    Circle()
                        .fill(.red)
                        .frame(width: 12, height: 12)
                }
                Text("REC")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.red)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(selectedJoinClassName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text("Live Class")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.58))
            }

            Spacer()

            HapticButton {
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 22, weight: .bold))
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(.white.opacity(0.62))
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 54)
        .padding(.bottom, 12)
        .background(Color(red: 0.15, green: 0.15, blue: 0.26))
    }

    private var callVideoArea: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08)

            HapticButton {
            } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.62))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(PressScaleButtonStyle())
            .position(x: 38, y: 38)

            VStack(spacing: 22) {
                Text("KA")
                    .font(.system(size: 54, weight: .black, design: .rounded))
                    .italic()
                    .foregroundStyle(.white)
                    .frame(width: 144, height: 144)
                    .background(Color.dashboardIndigo, in: Circle())
                    .scaleEffect(isCallViewPresented ? 1 : 0.86)

                VStack(spacing: 9) {
                    Text("Dr. Kofi Asante")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("TEACHER")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Color.dashboardEmerald, in: Capsule())
                }
            }

            VStack(spacing: 5) {
                Text("AM")
                    .font(.title.weight(.black))
                    .foregroundStyle(.white)
                Text("You")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.56))
            }
            .frame(width: 96, height: 112)
            .background(Color(red: 0.15, green: 0.15, blue: 0.26), in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.dashboardEmerald, lineWidth: 2)
            }
            .position(x: UIScreen.main.bounds.width - 66, y: 72)

            VStack {
                Spacer()
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white.opacity(0.58))
                        Text("5")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 13))
                    .overlay {
                        RoundedRectangle(cornerRadius: 13)
                            .stroke(.white.opacity(0.18), lineWidth: 1)
                    }

                    Spacer()

                    HapticButton {
                    } label: {
                        Image(systemName: "message.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.dashboardIndigo, in: Circle())
                            .overlay {
                                Circle()
                                    .stroke(Color.dashboardEmerald, lineWidth: 2)
                            }
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                .padding(16)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 330)
    }

    private var callControls: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
            callControlButton(
                symbol: isCallMuted ? "mic.slash.fill" : "mic.fill",
                label: isCallMuted ? "UNMUTE" : "MUTE",
                isActive: !isCallMuted,
                isDanger: false
            ) {
                isCallMuted.toggle()
            }

            callControlButton(
                symbol: isCallVideoOn ? "video.fill" : "video.slash.fill",
                label: "VIDEO",
                isActive: isCallVideoOn,
                isDanger: false
            ) {
                isCallVideoOn.toggle()
            }

            callControlButton(
                symbol: "hand.raised.fill",
                label: "RAISE",
                isActive: isCallHandRaised,
                isDanger: false
            ) {
                isCallHandRaised.toggle()
            }

            callControlButton(
                symbol: "xmark",
                label: "LEAVE",
                isActive: false,
                isDanger: true
            ) {
                dismissCallView()
            }
        }
    }

    private func callControlButton(symbol: String, label: String, isActive: Bool, isDanger: Bool, action: @escaping () -> Void) -> some View {
        HapticButton {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                action()
            }
        } label: {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 25, weight: .bold))
                    .rotationEffect(.degrees(isDanger ? 45 : 0))
                    .scaleEffect(symbol == "hand.raised.fill" && isCallHandRaised ? 1.12 : 1)
                Text(label)
                    .font(.caption2.weight(.black))
                    .tracking(0.5)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isDanger ? Color.red : Color(red: 0.18, green: 0.18, blue: 0.29), in: RoundedRectangle(cornerRadius: 17))
            .overlay {
                RoundedRectangle(cornerRadius: 17)
                    .stroke(isDanger ? Color.red.opacity(0.75) : Color.dashboardEmerald, lineWidth: 2)
            }
            .shadow(color: isActive && !isDanger ? Color.dashboardEmerald.opacity(0.22) : .clear, radius: 8, x: 0, y: 0)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private var voiceMessagePanel: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.dashboardEmerald)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(isVoiceRecording ? "Recording..." : "Voice Message Ready")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.dashboardEmerald)
                    Text(isVoiceRecording ? "Release to send your message" : "Hold the button below to speak")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.56))
                }

                Spacer()
            }
            .padding(16)
            .background(Color(red: 0.18, green: 0.18, blue: 0.29), in: RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.dashboardEmerald, lineWidth: 2)
            }

            HStack(spacing: 12) {
                ZStack {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                    if isVoiceRecording {
                        Circle()
                            .stroke(.white.opacity(0.28), lineWidth: 6)
                            .frame(width: 48, height: 48)
                            .scaleEffect(1.25)
                    }
                }
                Text(isVoiceRecording ? "RECORDING..." : "HOLD TO SPEAK")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color.dashboardEmerald.opacity(isVoiceRecording ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 18))
            .scaleEffect(isVoiceRecording ? 1.02 : 1)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isVoiceRecording {
                            withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                                isVoiceRecording = true
                            }
                        }
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                            isVoiceRecording = false
                        }
                    }
            )

            if isVoiceRecording {
                HStack(alignment: .center, spacing: 4) {
                    ForEach(Array([12, 20, 30, 16, 26, 34, 18, 28, 14, 24, 32, 18].enumerated()), id: \.offset) { index, height in
                        Capsule()
                            .fill(Color.dashboardEmerald)
                            .frame(width: 4, height: CGFloat(height))
                            .scaleEffect(y: index.isMultiple(of: 2) ? 0.78 : 1.12)
                    }
                }
                .frame(height: 38)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    private var tasksView: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Assignments")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            VStack(spacing: 20) {
                ForEach(assignments) { assignment in
                    assignmentCard(assignment)
                }
            }
        }
    }

    private func assignmentCard(_ assignment: AssignmentItem) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Text(assignment.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.82)

                Spacer(minLength: 8)

                statusBadge(assignment.status)
            }

            HStack(spacing: 13) {
                HStack(spacing: 7) {
                    Image(systemName: "calendar")
                        .font(.system(size: 17, weight: .semibold))
                    Text(assignment.dueDate)
                        .font(.subheadline.weight(.medium))
                }

                Text("•")
                    .font(.subheadline.weight(.bold))

                Text(assignment.points)
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.78)

            if assignment.status == .submitted {
                HapticButton {
                } label: {
                    HStack(spacing: 9) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(Color.dashboardEmerald)
                        Text("VIEW SUBMISSION")
                            .font(.headline.weight(.black))
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(PressScaleButtonStyle())
            } else {
                HStack(spacing: 12) {
                    HapticButton {
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 18, weight: .bold))
                            Text("SUBMIT NOW")
                                .font(.subheadline.weight(.black))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [Color.dashboardIndigo, Color(red: 0.24, green: 0.25, blue: 0.77)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                    }
                    .buttonStyle(PressScaleButtonStyle())

                    HapticButton {
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 18, weight: .bold))
                            Text("VIEW")
                                .font(.subheadline.weight(.black))
                        }
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
            }
        }
        .padding(22)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(assignment.status.accentColor, lineWidth: 4)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 13, x: 0, y: 8)
    }

    private var secondaryButtonBackground: Color {
        isDarkMode ? Color(red: 0.18, green: 0.22, blue: 0.30) : Color(red: 0.94, green: 0.96, blue: 0.98)
    }

    private func statusBadge(_ status: AssignmentStatus) -> some View {
        Text(status.title)
            .font(.caption.weight(.black))
            .foregroundStyle(status.textColor(isDarkMode: isDarkMode))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(status.backgroundColor(isDarkMode: isDarkMode), in: Capsule())
            .lineLimit(1)
    }

    private var moreView: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("More")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            VStack(spacing: 16) {
                ForEach(moreItems) { item in
                    moreRow(item)
                }
            }
        }
    }

    private func moreRow(_ item: MoreItem) -> some View {
        let isActive = activeMoreItemKind == item.kind

        return HapticButton {
            if item.kind == .group {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    activeMoreItemKind = item.kind
                    isGroupScreenPresented = true
                    isPaymentScreenPresented = false
                    isTutorScreenPresented = false
                    isHelpScreenPresented = false
                    isProfileScreenPresented = false
                }
            } else if item.kind == .payment {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    activeMoreItemKind = item.kind
                    isPaymentScreenPresented = true
                    isGroupScreenPresented = false
                    isTutorScreenPresented = false
                    isHelpScreenPresented = false
                    isProfileScreenPresented = false
                }
            } else if item.kind == .tutor {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    activeMoreItemKind = item.kind
                    isTutorScreenPresented = true
                    isGroupScreenPresented = false
                    isPaymentScreenPresented = false
                    isHelpScreenPresented = false
                    isProfileScreenPresented = false
                }
            } else if item.kind == .support {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    activeMoreItemKind = item.kind
                    isHelpScreenPresented = true
                    isGroupScreenPresented = false
                    isPaymentScreenPresented = false
                    isTutorScreenPresented = false
                    isProfileScreenPresented = false
                }
            } else if item.kind == .profile {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    activeMoreItemKind = item.kind
                    isProfileScreenPresented = true
                    isGroupScreenPresented = false
                    isPaymentScreenPresented = false
                    isTutorScreenPresented = false
                    isHelpScreenPresented = false
                }
            }
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 18)
                    .fill(item.iconBackground(isDarkMode: isDarkMode, isActive: isActive))
                    .frame(width: 62, height: 62)
                    .overlay {
                        Image(systemName: item.symbol)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(item.iconColor)
                    }

                Text(item.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer(minLength: 8)

                if let badge = item.badge {
                    Text(badge)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 8)
                        .background(Color.dashboardEmerald, in: Capsule())
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.secondary.opacity(0.72))
            }
            .padding(18)
            .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        isActive
                            ? Color.dashboardAmber
                            : Color.primary.opacity(isDarkMode ? 0.12 : 0.10),
                        lineWidth: isActive ? 4 : 2
                    )
            }
            .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private var profileView: some View {
        VStack(alignment: .leading, spacing: 16) {
            profileHeader
            studentIdentitySection
            personalInformationSection
            enrollmentSection
            profileScheduleSection
            progressSection
            profilePaymentSection
            accountSecuritySection
        }
    }

    private var profileHeader: some View {
        HStack(spacing: 12) {
            HapticButton {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    isProfileScreenPresented = false
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.14), in: Circle())
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel("Back to More")

            Spacer()

            Text("My Profile")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)

            Spacer()

            HapticButton {
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.14), in: Circle())
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel("Profile settings")
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color.dashboardIndigo, Color(red: 0.21, green: 0.22, blue: 0.64)],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.26), radius: 16, x: 0, y: 10)
    }

    private var studentIdentitySection: some View {
        profileDisclosureCard(title: "Student Identity", isOpen: $isStudentIdentityOpen) {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Text("AM")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 96)
                        .background(Color.dashboardEmerald, in: Circle())
                        .scaleEffect(isStudentIdentityOpen ? 1 : 0.82)

                    VStack(spacing: 8) {
                        Text("Abena Mensah")
                            .font(.title3.weight(.black))
                            .foregroundStyle(.primary)
                        HStack(spacing: 8) {
                            profilePill("English", foreground: Color.dashboardEmerald, background: Color.dashboardEmerald.opacity(isDarkMode ? 0.18 : 0.10))
                            profilePill("Level 1A", foreground: .secondary, background: secondaryButtonBackground)
                        }
                        Text("Student ID: STU-2026-0423")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 7) {
                            Circle()
                                .fill(Color.dashboardEmerald)
                                .frame(width: 8, height: 8)
                            Text("Active")
                                .font(.caption.weight(.bold))
                        }
                        .foregroundStyle(Color.dashboardEmerald)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.dashboardEmerald.opacity(isDarkMode ? 0.18 : 0.10), in: Capsule())
                    }
                }
                .frame(maxWidth: .infinity)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    profileStatCard(value: "Level 1A", label: "Current Level", color: Color.dashboardIndigo)
                    profileStatCard(value: "42", label: "Classes Attended", color: Color.dashboardEmerald)
                    profileStatCard(value: "38", label: "Assignments", color: Color.dashboardIndigo)
                    profileStatCard(value: "95%", label: "Attendance", color: Color.dashboardEmerald)
                }
            }
        }
    }

    private var personalInformationSection: some View {
        profileDisclosureCard(title: "Personal Information", isOpen: $isPersonalInformationOpen) {
            VStack(alignment: .leading, spacing: 14) {
                profileInfoRow(label: "Full Name", value: "Abena Mensah")
                profileInfoRow(label: "Email Address", value: "abena.mensah@example.com")
                profileInfoRow(label: "Phone Number", value: "+251 912 345 678")
                profileInfoRow(label: "Date of Birth", value: "2005-03-15")
                profileInfoRow(label: "Gender", value: "Female")
                profileInfoRow(label: "Nationality", value: "Ethiopian")
                profileInfoRow(label: "City/Location", value: "Addis Ababa")
            }
        }
    }

    private var enrollmentSection: some View {
        profileDisclosureCard(title: "My Enrollment", isOpen: $isEnrollmentOpen) {
            VStack(alignment: .leading, spacing: 14) {
                profileInfoRow(label: "Course Enrolled", value: "English")
                profileInfoRow(label: "Current Level", value: "Level 1A")
                profileInfoRow(label: "Section", value: "Section A")
                profileInfoRow(label: "Batch", value: "Batch 1")
                profileInfoRow(label: "Enrollment Date", value: "January 15, 2026")

                VStack(alignment: .leading, spacing: 6) {
                    Text("Enrollment Status")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    profilePill("Active", foreground: Color.dashboardEmerald, background: Color.dashboardEmerald.opacity(isDarkMode ? 0.18 : 0.10))
                }

                VStack(alignment: .leading, spacing: 7) {
                    Text("Full Classroom Name")
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                    Text("English Level 1A Batch 1")
                        .font(.title3.weight(.black))
                        .foregroundStyle(Color.dashboardIndigo)
                }
                .padding(15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.dashboardIndigo.opacity(isDarkMode ? 0.18 : 0.07), in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.dashboardIndigo, lineWidth: 2)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Assigned Teacher")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        Text("SK")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(Color.dashboardIndigo, in: Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Sarah Kwame")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)
                            Text("English Teacher")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    private var profileScheduleSection: some View {
        profileDisclosureCard(title: "My Schedule", isOpen: $isProfileScheduleOpen) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    scheduleDayCard(day: "Mon", date: "14", className: "English 1A", time: "10:00 AM", isToday: false, isTutorial: false, hasJoin: false)
                    scheduleDayCard(day: "Tue", date: "15", className: "Tutorial", time: "2:00 PM", isToday: false, isTutorial: true, hasJoin: false)
                    scheduleDayCard(day: "Wed", date: "16", className: "English 1A", time: "10:00 AM", isToday: true, isTutorial: false, hasJoin: true)
                }

                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 19, weight: .bold))
                    Text("No conflicts - Validated")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Color.dashboardEmerald)
            }
        }
    }

    private var progressSection: some View {
        profileDisclosureCard(title: "My Progress", isOpen: $isProgressOpen) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("Level 1A Progress")
                            .font(.headline.weight(.bold))
                        Spacer()
                        Text("24/30")
                            .font(.headline.weight(.black))
                            .foregroundStyle(Color.dashboardIndigo)
                    }

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(secondaryButtonBackground)
                            Capsule()
                                .fill(Color.dashboardIndigo)
                                .frame(width: proxy.size.width * (isProgressOpen ? 0.8 : 0))
                        }
                    }
                    .frame(height: 12)
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Attendance Rate")
                        .font(.headline.weight(.bold))
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .stroke(secondaryButtonBackground, lineWidth: 7)
                            Circle()
                                .trim(from: 0, to: isProgressOpen ? 0.95 : 0)
                                .stroke(Color.dashboardEmerald, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("95%")
                                .font(.title3.weight(.black))
                                .foregroundStyle(Color.dashboardEmerald)
                        }
                        .frame(width: 82, height: 82)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("42 of 44 classes")
                                .font(.headline.weight(.semibold))
                            Text("Excellent!")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color.dashboardEmerald)
                        }
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Assignments")
                        .font(.headline.weight(.bold))
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        profileStatCard(value: "42", label: "Assigned", color: Color.dashboardIndigo)
                        profileStatCard(value: "38", label: "Submitted", color: Color.dashboardIndigo)
                        profileStatCard(value: "4", label: "Pending", color: Color.dashboardIndigo)
                        profileStatCard(value: "35", label: "Graded", color: Color.dashboardEmerald)
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Certificates")
                        .font(.headline.weight(.bold))
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.secondary)
                                .frame(width: 48, height: 48)
                                .background(secondaryButtonBackground, in: Circle())
                            VStack(alignment: .leading, spacing: 3) {
                                Text("English Level 1A")
                                    .font(.headline.weight(.bold))
                                Text("80% complete")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        Text("6 more lessons to unlock")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(15)
                    .background(secondaryButtonBackground.opacity(isDarkMode ? 0.9 : 1), in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private var profilePaymentSection: some View {
        profileDisclosureCard(title: "Payment Information", isOpen: $isProfilePaymentOpen) {
            VStack(alignment: .leading, spacing: 14) {
                profileInfoRow(label: "Current Plan", value: "Monthly Subscription")
                profileInfoRow(label: "Amount Paid", value: "ETB 1,200")
                profileInfoRow(label: "Payment Date", value: "March 15, 2026")
                profileInfoRow(label: "Payment Method", value: "Telebirr")

                VStack(alignment: .leading, spacing: 6) {
                    Text("Payment Status")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    profilePill("Paid", foreground: Color.dashboardEmerald, background: Color.dashboardEmerald.opacity(isDarkMode ? 0.18 : 0.10))
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Payment History")
                        .font(.headline.weight(.bold))
                    paymentHistoryRow(date: "Mar 15, 2026", method: "Telebirr", amount: "ETB 1,200")
                    paymentHistoryRow(date: "Feb 15, 2026", method: "Stripe", amount: "ETB 1,200")
                    paymentHistoryRow(date: "Jan 15, 2026", method: "Manual", amount: "ETB 1,200")
                    paymentHistoryRow(date: "Dec 15, 2025", method: "Telebirr", amount: "ETB 1,200")
                    paymentHistoryRow(date: "Nov 15, 2025", method: "Stripe", amount: "ETB 1,200")
                }
            }
        }
    }

    private var accountSecuritySection: some View {
        profileDisclosureCard(title: "Account & Security", isOpen: $isAccountSecurityOpen) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.dashboardIndigo, in: Circle())
                    Text("Your account was set up by Bayise Tutor admin. You can update your password and details here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                }
                .padding(14)
                .background(Color.dashboardIndigo.opacity(isDarkMode ? 0.18 : 0.07), in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.dashboardIndigo, lineWidth: 2)
                }

                profileInfoRow(label: "Email", value: "ab***@example.com")

                VStack(alignment: .leading, spacing: 4) {
                    Text("Password")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HapticButton {
                    } label: {
                        Text("Change Password")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.dashboardIndigo)
                            .underline()
                    }
                    .buttonStyle(.plain)
                }

                profileInfoRow(label: "Phone Number", value: "+251 *** *** 678")
                profileInfoRow(label: "Last Login", value: "Today at 9:45 AM")
                profileInfoRow(label: "Account Created", value: "January 15, 2026")

                Divider()

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Two-Factor Auth")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                        Text("Extra security layer")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Toggle("", isOn: $isTwoFactorEnabled)
                        .labelsHidden()
                        .tint(Color.dashboardEmerald)
                }
            }
        }
    }

    private func profileDisclosureCard<Content: View>(
        title: String,
        isOpen: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            HapticButton {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.88)) {
                    isOpen.wrappedValue.toggle()
                }
            } label: {
                HStack {
                    Text(title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isOpen.wrappedValue ? 180 : 0))
                }
                .padding(18)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isOpen.wrappedValue {
                content()
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
        .clipped()
    }

    private func profileInfoRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func profilePill(_ text: String, foreground: Color, background: Color) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(background, in: Capsule())
    }

    private func profileStatCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.title2.weight(.black))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(minHeight: 28)
        }
        .frame(maxWidth: .infinity)
        .padding(13)
        .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 14))
    }

    private func scheduleDayCard(day: String, date: String, className: String, time: String, isToday: Bool, isTutorial: Bool, hasJoin: Bool) -> some View {
        let accent = isTutorial ? Color.dashboardEmerald : Color.dashboardIndigo

        return VStack(spacing: 10) {
            VStack(spacing: 5) {
                Text(day)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(date)
                    .font(.headline.weight(.black))
                    .foregroundStyle(isToday ? .white : .primary)
                    .frame(width: 38, height: 38)
                    .background(isToday ? Color.dashboardIndigo : secondaryButtonBackground, in: Circle())
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .top) {
                    Text(className)
                        .font(.caption.weight(.black))
                        .foregroundStyle(accent)
                        .lineLimit(2)
                    Spacer(minLength: 0)
                    if isToday {
                        Circle()
                            .fill(Color.dashboardEmerald)
                            .frame(width: 8, height: 8)
                    }
                }
                Text(time)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                if hasJoin {
                    Text("JOIN")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(accent.opacity(isDarkMode ? 0.18 : 0.07), in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isToday ? Color.dashboardIndigo : accent.opacity(0.35), lineWidth: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func paymentHistoryRow(date: String, method: String, amount: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(date)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(method)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("Paid")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.dashboardEmerald)
                Text(amount)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.primary)
            }
        }
        .padding(14)
        .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 14))
    }

    private var helpView: some View {
        VStack(alignment: .leading, spacing: 22) {
            helpHeader
            contactCard
            quickHelpSection
            supportTicketsSection
            commonQuestionsSection
        }
    }

    private var helpHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                HapticButton {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                        isHelpScreenPresented = false
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.14), in: Circle())
                }
                .buttonStyle(PressScaleButtonStyle())
                .accessibilityLabel("Back to More")

                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Help & Support")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
                Text("We're here to help you")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.80))
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.dashboardIndigo, Color(red: 0.21, green: 0.22, blue: 0.64)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.26), radius: 16, x: 0, y: 10)
    }

    private var contactCard: some View {
        VStack(alignment: .center, spacing: 16) {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.18))
                .frame(width: 56, height: 56)
                .overlay {
                    Image(systemName: "message.fill")
                        .font(.system(size: 27, weight: .bold))
                        .foregroundStyle(.white)
                }

            VStack(spacing: 5) {
                Text("Need Help Now?")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                Text("Mon-Sat, 9 AM - 6 PM")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.72))
            }

            VStack(spacing: 11) {
                contactLine(icon: "envelope.fill", text: "support@bayisetutor.com")
                contactLine(icon: "phone.fill", text: "+251 911 234 567")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)

            HapticButton {
                selectedSupportTicket = nil
                supportTicketSubject = "Live chat request"
                supportTicketDetails = ""
                isSupportTicketSheetPresented = true
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "message.fill")
                        .font(.system(size: 19, weight: .bold))
                    Text("START LIVE CHAT")
                        .font(.headline.weight(.black))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.dashboardEmerald, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(22)
        .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.dashboardEmerald, lineWidth: 2)
        }
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.24), radius: 14, x: 0, y: 8)
    }

    private func contactLine(icon: String, text: String) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .frame(width: 23)
            Text(text)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .foregroundStyle(.white)
    }

    private var quickHelpSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Help")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 13) {
                ForEach(helpCategories) { category in
                    HapticButton {
                        selectedSupportTicket = nil
                        supportTicketSubject = "\(category.label) support"
                        supportTicketDetails = ""
                        isSupportTicketSheetPresented = true
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: category.symbol)
                                .font(.system(size: 34, weight: .semibold))
                                .foregroundStyle(category.color)
                                .frame(height: 39)
                            Text(category.label)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.80)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
            }

            HapticButton {
                selectedSupportTicket = nil
                supportTicketSubject = ""
                supportTicketDetails = ""
                isSupportTicketSheetPresented = true
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .black))
                    Text("CREATE SUPPORT TICKET")
                        .font(.headline.weight(.black))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
                .foregroundStyle(Color.dashboardIndigo)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.dashboardIndigo, lineWidth: 2)
                }
            }
            .buttonStyle(PressScaleButtonStyle())
        }
    }

    private var supportTicketsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your Support Tickets")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 13) {
                ForEach(supportTickets) { ticket in
                    supportTicketRow(ticket)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
            }
        }
    }

    private func supportTicketRow(_ ticket: SupportTicket) -> some View {
        HapticButton {
            selectedSupportTicket = ticket
            isSupportTicketSheetPresented = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    HStack(spacing: 8) {
                        Text("#\(ticket.id)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        if ticket.priority == .high {
                            Text("HIGH")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .background(.red, in: RoundedRectangle(cornerRadius: 6))
                        }
                    }

                    Spacer(minLength: 8)

                    ticketStatusBadge(ticket.status)
                }

                Text(ticket.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text("Updated \(ticket.updatedAt)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(ticket.status == .inProgress ? Color.dashboardAmber : Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1.5)
            }
            .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private func ticketStatusBadge(_ status: TicketStatus) -> some View {
        HStack(spacing: 5) {
            Image(systemName: status.symbol)
                .font(.system(size: 12, weight: .bold))
            Text(status.title)
                .font(.caption2.weight(.black))
        }
        .foregroundStyle(status.foregroundColor(isDarkMode: isDarkMode))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(status.backgroundColor(isDarkMode: isDarkMode), in: Capsule())
        .overlay {
            Capsule()
                .stroke(status.borderColor(isDarkMode: isDarkMode), lineWidth: 1)
        }
    }

    private var commonQuestionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Common Questions")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 12) {
                ForEach(commonQuestions) { question in
                    helpQuestionRow(question)
                }
            }
        }
        .padding(.bottom, 8)
    }

    private func helpQuestionRow(_ question: HelpQuestion) -> some View {
        let isExpanded = expandedHelpQuestionID == question.id

        return VStack(spacing: 0) {
            HapticButton {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                    expandedHelpQuestionID = isExpanded ? nil : question.id
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.red)

                    Text(question.question)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                Text(question.answer)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.leading, 36)
                    .padding(.bottom, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .clipped()
    }

    private var supportTicketSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                if let ticket = selectedSupportTicket {
                    ticketDetailSheet(ticket)
                } else {
                    createTicketSheet
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(dashboardBackground)
            .navigationTitle(selectedSupportTicket == nil ? "New Ticket" : "Ticket Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        isSupportTicketSheetPresented = false
                    }
                }
            }
        }
    }

    private func ticketDetailSheet(_ ticket: SupportTicket) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("#\(ticket.id)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                ticketStatusBadge(ticket.status)
            }

            Text(ticket.title)
                .font(.title2.weight(.black))
                .foregroundStyle(.primary)

            Text("Updated \(ticket.updatedAt)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            Text(ticket.detail)
                .font(.body)
                .foregroundStyle(.primary)
                .lineSpacing(4)

            Spacer(minLength: 0)

            HapticButton {
                isSupportTicketSheetPresented = false
            } label: {
                Text(ticket.status == .resolved ? "CLOSE" : "ADD REPLY")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(PressScaleButtonStyle())
        }
    }

    private var createTicketSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tell support what happened and the team will follow up during support hours.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("Subject", text: $supportTicketSubject)
                .textInputAutocapitalization(.sentences)
                .padding(.horizontal, 14)
                .frame(minHeight: 52)
                .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 15))
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
                }

            TextEditor(text: $supportTicketDetails)
                .frame(minHeight: 130)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 15))
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
                }

            Spacer(minLength: 0)

            HapticButton {
                isSupportTicketSheetPresented = false
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("SUBMIT TICKET")
                        .font(.headline.weight(.black))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 16))
                .opacity(supportTicketSubject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
            }
            .buttonStyle(PressScaleButtonStyle())
            .disabled(supportTicketSubject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var tutorView: some View {
        VStack(alignment: .leading, spacing: 22) {
            tutorHeader
            tutorSessionTypeSelector
            howItWorksSection
            availableTutorsSection
            upcomingTutorSessionsSection
        }
    }

    private var tutorHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                HapticButton {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                        isTutorScreenPresented = false
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.white.opacity(0.14), in: Circle())
                }
                .buttonStyle(PressScaleButtonStyle())
                .accessibilityLabel("Back to More")

                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Get a Tutor")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
                Text("Book one-on-one tutoring")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.80))
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.dashboardIndigo, Color(red: 0.22, green: 0.24, blue: 0.68)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.26), radius: 16, x: 0, y: 10)
    }

    private var tutorSessionTypeSelector: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(TutorSessionType.allCases) { sessionType in
                tutorSessionTypeButton(sessionType)
            }
        }
    }

    private func tutorSessionTypeButton(_ sessionType: TutorSessionType) -> some View {
        let isSelected = selectedTutorSessionType == sessionType

        return HapticButton {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                selectedTutorSessionType = sessionType
            }
        } label: {
            VStack(spacing: 10) {
                Image(systemName: sessionType.symbol)
                    .font(.system(size: 39, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.dashboardEmerald : Color.secondary.opacity(0.72))
                    .frame(height: 44)

                Text(sessionType.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                Text("ETB \(sessionType.price)")
                    .font(.title3.weight(.black))
                    .foregroundStyle(Color.dashboardIndigo)

                Text(sessionType.duration)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 21)
            .padding(.horizontal, 12)
            .background(
                isSelected
                    ? (isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88))
                    : Color.cardBackground(isDarkMode),
                in: RoundedRectangle(cornerRadius: 22)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(isSelected ? Color.dashboardEmerald : Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 2)
            }
            .scaleEffect(isSelected ? 1.02 : 1)
            .shadow(color: .black.opacity(isDarkMode ? 0.15 : 0.06), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How It Works")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 15) {
                ForEach(tutorSteps) { step in
                    HStack(spacing: 14) {
                        Text("\(step.number)")
                            .font(.headline.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.dashboardIndigo, in: Circle())

                        Text(step.text)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)

                        Spacer(minLength: 0)
                    }
                    .transition(.move(edge: .leading).combined(with: .opacity))
                }
            }
        }
        .padding(18)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }

    private var availableTutorsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Available Tutors")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(tutors) { tutor in
                    tutorCard(tutor, price: selectedTutorSessionType.price)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    private func tutorCard(_ tutor: TutorItem, price: Int) -> some View {
        let isBooking = bookingTutorID == tutor.id

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                Text(tutor.initials)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 62, height: 62)
                    .background(tutor.avatarColor, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text(tutor.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                    Text(tutor.subject)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 5) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.dashboardAmber)
                        Text(String(format: "%.1f", tutor.rating))
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(.primary)
                        Text("(\(tutor.reviews))")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 3)
                }

                Spacer(minLength: 0)

                Text("ETB \(price)")
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color.dashboardIndigo)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.dashboardIndigo.opacity(isDarkMode ? 0.18 : 0.10), in: Capsule())
            }

            HStack(spacing: 12) {
                tutorMetaLabel(icon: "book.fill", text: "\(tutor.experience) years", color: Color.dashboardEmerald)
                Circle()
                    .fill(Color.secondary.opacity(0.35))
                    .frame(width: 4, height: 4)
                tutorMetaLabel(
                    icon: "clock.fill",
                    text: tutor.availability,
                    color: tutor.availableToday ? Color.dashboardEmerald : Color.dashboardAmber
                )
            }
            .font(.caption.weight(.bold))

            HapticButton {
                bookTutor(tutor)
            } label: {
                HStack(spacing: 9) {
                    if isBooking {
                        ProgressView()
                            .tint(.white)
                        Text("BOOKING...")
                            .font(.headline.weight(.black))
                    } else {
                        Image(systemName: "calendar")
                            .font(.system(size: 19, weight: .bold))
                        Text("BOOK SESSION")
                            .font(.headline.weight(.black))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 16))
                .opacity(isBooking ? 0.76 : 1)
                .scaleEffect(isBooking ? 0.99 : 1)
            }
            .buttonStyle(PressScaleButtonStyle())
            .disabled(bookingTutorID != nil)
        }
        .padding(18)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }

    private func tutorMetaLabel(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
            Text(text)
                .lineLimit(1)
                .minimumScaleFactor(0.74)
        }
        .foregroundStyle(color)
    }

    private var upcomingTutorSessionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Upcoming Sessions")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(upcomingTutorSessions) { session in
                    upcomingTutorSessionCard(session)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    private func upcomingTutorSessionCard(_ session: UpcomingTutorSession) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 14) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.dashboardIndigo)
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image(systemName: "video.fill")
                            .font(.system(size: 23, weight: .bold))
                            .foregroundStyle(.white)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.subject)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                    Text(session.tutor)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            HStack(spacing: 12) {
                tutorMetaLabel(icon: "calendar", text: session.date, color: Color.dashboardIndigo)
                Circle()
                    .fill(Color.secondary.opacity(0.35))
                    .frame(width: 4, height: 4)
                tutorMetaLabel(icon: "clock.fill", text: session.time, color: Color.dashboardIndigo)
            }
            .font(.caption.weight(.semibold))

            HapticButton {
            } label: {
                Text("View Details")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.dashboardIndigo)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 15))
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(18)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }

    private func bookTutor(_ tutor: TutorItem) {
        guard bookingTutorID == nil else { return }
        bookingTutorID = tutor.id

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                if bookingTutorID == tutor.id {
                    bookingTutorID = nil
                }
            }
        }
    }

    private var paymentView: some View {
        VStack(alignment: .leading, spacing: 18) {
            paymentHeader
            dueAlert
            planCard
            paymentMethodsSection
            selectedPaymentForm
                .transition(.move(edge: .bottom).combined(with: .opacity))
            paymentHistorySection
            payButton
        }
    }

    private var paymentHeader: some View {
        HStack(spacing: 12) {
            HapticButton {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                    isPaymentScreenPresented = false
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.primary)
                    .frame(width: 42, height: 42)
                    .background(Color.cardBackground(isDarkMode), in: Circle())
                    .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 8, x: 0, y: 5)
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel("Back to More")

            VStack(alignment: .leading, spacing: 3) {
                Text("Payment")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.primary)
                Text("English Level 1A")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var dueAlert: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.dashboardAmber)
                .frame(width: 58, height: 58)
                .overlay {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 27, weight: .bold))
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.black))
                    Text("DUE IN 5 DAYS")
                        .font(.caption.weight(.black))
                }
                .foregroundStyle(Color.dashboardAmber)

                Text("ETB 1,200")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            isDarkMode ? Color(red: 0.24, green: 0.16, blue: 0.07) : Color(red: 1.0, green: 0.96, blue: 0.84),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.dashboardAmber, lineWidth: 2)
        }
    }

    private var planCard: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Monthly Plan")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                    Text("English Level 1A")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("1,200")
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(Color.dashboardIndigo)
                    Text("ETB/month")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 19, weight: .bold))
                Text("Active until Apr 30, 2026")
                    .font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.dashboardEmerald)
            .padding(13)
            .background(
                isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88),
                in: RoundedRectangle(cornerRadius: 15)
            )
        }
        .padding(18)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }

    private var paymentMethodsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose Payment Method")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 12) {
                ForEach(paymentMethods) { method in
                    paymentMethodRow(method)
                }
            }
        }
    }

    private func paymentMethodRow(_ method: PaymentMethod) -> some View {
        let isSelected = selectedPaymentMethod == method

        return HapticButton {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                selectedPaymentMethod = method
            }
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 15)
                    .fill(method.iconBackground(isDarkMode: isDarkMode))
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image(systemName: method.symbol)
                            .font(.system(size: 23, weight: .bold))
                            .foregroundStyle(method.iconColor)
                    }
                    .scaleEffect(isSelected ? 1.06 : 1)

                VStack(alignment: .leading, spacing: 3) {
                    Text(method.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(method.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(Color.dashboardEmerald)
                        .frame(width: 32, height: 32)
                        .overlay {
                            Circle()
                                .stroke(Color.dashboardEmerald, lineWidth: 2)
                        }
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(15)
            .background(
                isSelected
                    ? (isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88))
                    : Color.cardBackground(isDarkMode),
                in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.dashboardEmerald : Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 2)
            }
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    @ViewBuilder
    private var selectedPaymentForm: some View {
        switch selectedPaymentMethod {
        case .card:
            cardPaymentForm
        case .telebirr:
            telebirrForm
        case .paypal:
            paypalForm
        case .manual:
            manualPaymentForm
        }
    }

    private var cardPaymentForm: some View {
        VStack(spacing: 14) {
            TextField("Card number", text: Binding(get: { cardNumber }, set: { cardNumber = formatCardNumber($0) }))
                .keyboardType(.numberPad)
                .paymentFieldStyle(isDarkMode: isDarkMode)

            HStack(spacing: 12) {
                TextField("MM/YY", text: Binding(get: { cardExpiry }, set: { cardExpiry = formatExpiry($0) }))
                    .keyboardType(.numberPad)
                    .paymentFieldStyle(isDarkMode: isDarkMode)

                TextField("CVV", text: Binding(get: { cardCVV }, set: { cardCVV = digitsOnly($0, limit: 4) }))
                    .keyboardType(.numberPad)
                    .paymentFieldStyle(isDarkMode: isDarkMode)
            }
        }
        .paymentFormCard(isDarkMode: isDarkMode)
    }

    private var telebirrForm: some View {
        VStack(spacing: 14) {
            paymentInfoRow(
                icon: "iphone",
                title: "Pay with Telebirr",
                subtitle: "Enter your registered phone number",
                colors: [Color.pink, Color.purple]
            )

            HStack(spacing: 8) {
                Text("+251")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("9XX XXX XXXX", text: Binding(get: { telebirrPhone }, set: { telebirrPhone = formatPhone($0) }))
                    .keyboardType(.numberPad)
            }
            .paymentFieldStyle(isDarkMode: isDarkMode)

            Text("You will receive a payment confirmation on your phone.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .paymentFormCard(isDarkMode: isDarkMode)
    }

    private var paypalForm: some View {
        VStack(spacing: 14) {
            paymentInfoRow(
                icon: "globe",
                title: "Pay with PayPal",
                subtitle: "Secure international payment",
                colors: [Color.blue.opacity(0.18), Color.blue.opacity(0.10)],
                iconColor: .blue
            )

            TextField("PayPal email address", text: $paypalEmail)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .paymentFieldStyle(isDarkMode: isDarkMode)

            Text("You will be redirected to PayPal to complete payment.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .paymentFormCard(isDarkMode: isDarkMode)
    }

    private var manualPaymentForm: some View {
        VStack(spacing: 14) {
            Text("Manual payments need approval (24hrs)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.dashboardAmber)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(
                    isDarkMode ? Color(red: 0.24, green: 0.16, blue: 0.07) : Color(red: 1.0, green: 0.96, blue: 0.84),
                    in: RoundedRectangle(cornerRadius: 14)
                )

            TextField("Reference number", text: $manualReference)
                .textInputAutocapitalization(.characters)
                .paymentFieldStyle(isDarkMode: isDarkMode)

            if let selectedReceiptFileName = receiptFileName {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.dashboardEmerald.opacity(0.16))
                        .frame(width: 44, height: 44)
                        .overlay {
                            Image(systemName: "photo.fill")
                                .foregroundStyle(Color.dashboardEmerald)
                        }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(selectedReceiptFileName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Text("Image attached")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    HapticButton {
                        selectedReceiptItem = nil
                        receiptFileName = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .black))
                            .foregroundStyle(.red)
                            .frame(width: 34, height: 34)
                            .background(Color.red.opacity(0.10), in: Circle())
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                .padding(14)
                .overlay(alignment: .center) {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.dashboardEmerald, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                }
                .background(
                    isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88),
                    in: RoundedRectangle(cornerRadius: 16)
                )
            } else {
                PhotosPicker(selection: $selectedReceiptItem, matching: .images) {
                    VStack(spacing: 9) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 48, height: 48)
                            .background(secondaryButtonBackground, in: Circle())
                        Text("Upload Receipt")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                        Text("Optional")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .overlay(alignment: .center) {
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Color.primary.opacity(isDarkMode ? 0.18 : 0.13), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                    }
                }
                .buttonStyle(.plain)
                .onChange(of: selectedReceiptItem) { _, newItem in
                    if newItem != nil {
                        receiptFileName = "Receipt image selected"
                    }
                }
            }
        }
        .paymentFormCard(isDarkMode: isDarkMode)
    }

    private func paymentInfoRow(icon: String, title: String, subtitle: String, colors: [Color], iconColor: Color = Color.white) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(iconColor)
                }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 14))
    }

    private var paymentHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment History")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 11) {
                ForEach(paymentHistory) { payment in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(payment.month)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)
                            Text("ETB \(payment.amount)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 6) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .black))
                            Text("PAID")
                                .font(.caption.weight(.black))
                        }
                        .foregroundStyle(Color.dashboardEmerald)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88),
                            in: Capsule()
                        )
                    }
                    .padding(15)
                    .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 18))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
                    }
                }
            }
        }
    }

    private var payButton: some View {
        HapticButton {
            processPayment()
        } label: {
            HStack(spacing: 10) {
                if isPaymentProcessing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: selectedPaymentMethod.payButtonSymbol)
                        .font(.system(size: 21, weight: .bold))
                    Text(selectedPaymentMethod.payButtonTitle(amount: "1,200"))
                        .font(.headline.weight(.black))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(Color.dashboardIndigo, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.18 : 0.28), radius: 16, x: 0, y: 10)
        }
        .buttonStyle(PressScaleButtonStyle())
        .disabled(isPaymentProcessing)
        .padding(.top, 4)
    }

    private func processPayment() {
        guard !isPaymentProcessing else { return }
        isPaymentProcessing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                isPaymentProcessing = false
            }
        }
    }

    private func formatCardNumber(_ value: String) -> String {
        let digits = digitsOnly(value, limit: 16)
        return stride(from: 0, to: digits.count, by: 4)
            .map { index in
                let start = digits.index(digits.startIndex, offsetBy: index)
                let end = digits.index(start, offsetBy: min(4, digits.distance(from: start, to: digits.endIndex)))
                return String(digits[start..<end])
            }
            .joined(separator: " ")
    }

    private func formatExpiry(_ value: String) -> String {
        let digits = digitsOnly(value, limit: 4)
        guard digits.count > 2 else { return digits }
        let split = digits.index(digits.startIndex, offsetBy: 2)
        return "\(digits[..<split])/\(digits[split...])"
    }

    private func formatPhone(_ value: String) -> String {
        let digits = digitsOnly(value, limit: 10)
        if digits.count <= 4 { return digits }
        if digits.count <= 7 {
            let split = digits.index(digits.startIndex, offsetBy: 4)
            return "\(digits[..<split]) \(digits[split...])"
        }
        let first = digits.index(digits.startIndex, offsetBy: 4)
        let second = digits.index(first, offsetBy: 3)
        return "\(digits[..<first]) \(digits[first..<second]) \(digits[second...])"
    }

    private func digitsOnly(_ value: String, limit: Int) -> String {
        String(value.filter { $0.isNumber }.prefix(limit))
    }

    private var groupChatView: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                HapticButton {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                        isGroupScreenPresented = false
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(width: 42, height: 42)
                        .background(Color.cardBackground(isDarkMode), in: Circle())
                        .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 8, x: 0, y: 5)
                }
                .buttonStyle(PressScaleButtonStyle())
                .accessibilityLabel("Back to More")

                VStack(alignment: .leading, spacing: 3) {
                    Text("Group Chat")
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("Mathematics · Level 1B")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            groupSection
            pinnedAnnouncement
            chatMessagesSection
        }
    }

    private var groupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Group")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)

            HapticButton {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                    isGroupExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.dashboardEmerald)
                        .frame(width: 52, height: 52)
                        .overlay {
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 23, weight: .bold))
                                .foregroundStyle(.white)
                        }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mathematics")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                        Text("Level 1B · 22 members")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                    }

                    Spacer()

                    Image(systemName: isGroupExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white.opacity(0.72))
                }
                .padding(14)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
            }
            .buttonStyle(PressScaleButtonStyle())

            if isGroupExpanded {
                HStack(spacing: 10) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 18, weight: .bold))
                    Text("Next class: Tomorrow at 9:00 AM")
                        .font(.subheadline.weight(.semibold))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white.opacity(0.84))
                .padding(14)
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color.dashboardIndigo, Color(red: 0.20, green: 0.23, blue: 0.62)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .shadow(color: Color.dashboardIndigo.opacity(isDarkMode ? 0.16 : 0.24), radius: 13, x: 0, y: 8)
    }

    private var pinnedAnnouncement: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "pin.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.red)
                .rotationEffect(.degrees(35))

            VStack(alignment: .leading, spacing: 4) {
                Text("Pinned")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .tracking(0.7)
                    .foregroundStyle(.red)
                Text("Quiz tomorrow at 10 AM")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text("Review chapters 1-3")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            isDarkMode
                ? Color(red: 0.18, green: 0.16, blue: 0.10)
                : Color(red: 1.0, green: 0.97, blue: 0.88),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(isDarkMode ? 0.10 : 0.08), lineWidth: 1)
        }
    }

    private var chatMessagesSection: some View {
        VStack(spacing: 16) {
            ForEach(visibleGroupMessages) { message in
                chatBubble(message)
                    .transition(.move(edge: message.isYou ? .trailing : .leading).combined(with: .opacity))
            }
        }
        .padding(16)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }

    private func chatBubble(_ message: GroupChatMessage) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if message.isYou {
                Spacer(minLength: 36)
                messageContent(message)
                avatar(initials: message.initials, isOwn: true)
            } else {
                avatar(initials: message.initials, isOwn: false)
                messageContent(message)
                Spacer(minLength: 36)
            }
        }
    }

    private func messageContent(_ message: GroupChatMessage) -> some View {
        VStack(alignment: message.isYou ? .trailing : .leading, spacing: 6) {
            HStack(spacing: 7) {
                if message.isYou {
                    Text("(You)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text(message.sender)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.primary)

                if message.isTeacher {
                    Text("TEACHER")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(Color.dashboardAmber)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .overlay {
                            Capsule()
                                .stroke(Color.dashboardAmber, lineWidth: 1)
                        }
                }
            }

            Text(message.content)
                .font(.subheadline)
                .foregroundStyle(message.isYou ? .white : .primary)
                .lineSpacing(2)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(
                    message.isYou
                        ? Color.dashboardIndigo
                        : (isDarkMode ? Color(red: 0.14, green: 0.24, blue: 0.20) : Color(red: 0.88, green: 0.97, blue: 0.90)),
                    in: UnevenRoundedRectangle(
                        cornerRadii: RectangleCornerRadii(
                            topLeading: 18,
                            bottomLeading: message.isYou ? 18 : 5,
                            bottomTrailing: message.isYou ? 5 : 18,
                            topTrailing: 18
                        ),
                        style: .continuous
                    )
                )

            Text(message.time)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private func avatar(initials: String, isOwn: Bool) -> some View {
        Text(initials)
            .font(.caption.weight(.black))
            .foregroundStyle(.white)
            .frame(width: 42, height: 42)
            .background(isOwn ? Color.dashboardEmerald : Color.dashboardIndigo, in: Circle())
    }

    private var messageInputBar: some View {
        HStack(spacing: 9) {
            HapticButton {
            } label: {
                Image(systemName: "paperclip")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 38, height: 38)
            }
            .buttonStyle(PressScaleButtonStyle())

            TextField("Type a message...", text: $messageDraft)
                .textInputAutocapitalization(.sentences)
                .padding(.horizontal, 14)
                .frame(height: 42)
                .background(secondaryButtonBackground, in: RoundedRectangle(cornerRadius: 15))

            HapticButton {
                isRecording.toggle()
            } label: {
                Image(systemName: "mic.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(isRecording ? .red : .secondary)
                    .frame(width: 38, height: 38)
                    .background(isRecording ? Color.red.opacity(0.12) : Color.clear, in: Circle())
            }
            .buttonStyle(PressScaleButtonStyle())

            HapticButton {
                sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(messageDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.secondary.opacity(0.45) : Color.dashboardIndigo, in: Circle())
            }
            .buttonStyle(PressScaleButtonStyle())
            .disabled(messageDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(12)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 12, x: 0, y: 7)
    }

    private func sendMessage() {
        let trimmed = messageDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
            sentGroupMessages.append(
                GroupChatMessage(
                    sender: "Abena",
                    initials: "AM",
                    content: trimmed,
                    time: "Now",
                    isTeacher: false,
                    isYou: true
                )
            )
        }
        messageDraft = ""
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(quickActions) { action in
                    quickActionCard(action)
                }
            }
        }
    }

    private func quickActionCard(_ action: QuickAction) -> some View {
        HapticButton {
            navigateQuickAction(action)
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                colors: action.colors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                        .shadow(color: action.colors.last?.opacity(0.30) ?? .clear, radius: 10, x: 0, y: 8)
                        .overlay {
                            Image(systemName: action.symbol)
                                .font(.system(size: 29, weight: .bold))
                                .foregroundStyle(.white)
                        }

                    if let badge = action.badge {
                        Text(badge)
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Color.dashboardEmerald, in: Circle())
                            .offset(x: 9, y: -9)
                    }
                }

                Text(action.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .padding(18)
            .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                actionBorder(action)
            }
            .shadow(color: .black.opacity(isDarkMode ? 0.18 : 0.08), radius: 13, x: 0, y: 8)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private func navigateQuickAction(_ action: QuickAction) {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            switch action.title {
            case "Watch Lessons":
                activeTab = .lessons
                isGroupScreenPresented = false
                isPaymentScreenPresented = false
                isTutorScreenPresented = false
                isHelpScreenPresented = false
                isProfileScreenPresented = false
            case "Assignments":
                activeTab = .tasks
                isGroupScreenPresented = false
                isPaymentScreenPresented = false
                isTutorScreenPresented = false
                isHelpScreenPresented = false
                isProfileScreenPresented = false
            case "My Group":
                activeTab = .more
                activeMoreItemKind = .group
                isGroupScreenPresented = true
                isPaymentScreenPresented = false
                isTutorScreenPresented = false
                isHelpScreenPresented = false
                isProfileScreenPresented = false
            case "Payment":
                activeTab = .more
                activeMoreItemKind = .payment
                isPaymentScreenPresented = true
                isGroupScreenPresented = false
                isTutorScreenPresented = false
                isHelpScreenPresented = false
                isProfileScreenPresented = false
            default:
                break
            }
        }
    }

    @ViewBuilder
    private func actionBorder(_ action: QuickAction) -> some View {
        switch action.borderEdge {
        case .leading:
            HStack {
                RoundedRectangle(cornerRadius: 2)
                    .fill(action.borderColor)
                    .frame(width: 4)
                Spacer()
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
        case .trailing:
            HStack {
                Spacer()
                RoundedRectangle(cornerRadius: 2)
                    .fill(action.borderColor)
                    .frame(width: 4)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
        case .all:
            RoundedRectangle(cornerRadius: 20)
                .stroke(action.borderColor, lineWidth: 4)
        }
    }

    private var paymentAlert: some View {
        HStack(alignment: .top, spacing: 18) {
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: [Color.dashboardAmberSoft, Color.dashboardAmber],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 72, height: 72)
                .overlay {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)
                }
                .shadow(color: Color.dashboardAmber.opacity(0.26), radius: 12, x: 0, y: 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("Payment Due Soon")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.dashboardAmber)
                Text("ETB 1,200 · Due Apr 16")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: isDarkMode
                    ? [Color(red: 0.22, green: 0.13, blue: 0.04), Color(red: 0.16, green: 0.08, blue: 0.03)]
                    : [Color(red: 1.0, green: 0.97, blue: 0.89), Color(red: 1.0, green: 0.94, blue: 0.84)],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.dashboardAmber, lineWidth: 4)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.16 : 0.07), radius: 12, x: 0, y: 7)
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)

            VStack(spacing: 14) {
                ForEach(activities) { activity in
                    activityRow(activity)
                }
            }
        }
    }

    private func activityRow(_ activity: ActivityItem) -> some View {
        HStack(spacing: 14) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: activity.colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 58)
                .overlay {
                    Image(systemName: activity.symbol)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(activity.title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(activity.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            Text(activity.time)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(16)
        .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 18))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(activity.accent)
                .frame(width: 4)
                .padding(.vertical, 10)
        }
        .shadow(color: .black.opacity(isDarkMode ? 0.16 : 0.07), radius: 10, x: 0, y: 6)
    }

    private func labelRow(symbol: String, text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 22)
            Text(text)
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(color)
    }
}

private enum DashboardTab: String, CaseIterable, Identifiable {
    case home
    case lessons
    case schedule
    case tasks
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .lessons:
            return "Lessons"
        case .schedule:
            return "Schedule"
        case .tasks:
            return "Tasks"
        case .more:
            return "More"
        }
    }

    var symbol: String {
        switch self {
        case .home:
            return "house.fill"
        case .lessons:
            return "book.fill"
        case .schedule:
            return "calendar"
        case .tasks:
            return "checkmark.square.fill"
        case .more:
            return "ellipsis"
        }
    }

    var badge: String? {
        switch self {
        case .lessons:
            return "3"
        case .tasks:
            return "2"
        default:
            return nil
        }
    }
}

private struct QuickAction: Identifiable {
    let id = UUID()
    let title: String
    let symbol: String
    let badge: String?
    let colors: [Color]
    let borderColor: Color
    let borderEdge: BorderEdge

    static let sampleData = [
        QuickAction(
            title: "Watch Lessons",
            symbol: "play.fill",
            badge: "3",
            colors: [Color.dashboardIndigo, Color(red: 0.18, green: 0.19, blue: 0.52)],
            borderColor: Color.dashboardIndigo,
            borderEdge: .leading
        ),
        QuickAction(
            title: "Assignments",
            symbol: "doc.text.fill",
            badge: "2",
            colors: [Color.pink, Color(red: 0.86, green: 0.16, blue: 0.42)],
            borderColor: Color.pink,
            borderEdge: .trailing
        ),
        QuickAction(
            title: "My Group",
            symbol: "person.3.fill",
            badge: "5",
            colors: [Color.dashboardEmeraldSoft, Color.dashboardEmerald],
            borderColor: Color.dashboardEmerald,
            borderEdge: .leading
        ),
        QuickAction(
            title: "Payment",
            symbol: "creditcard.fill",
            badge: nil,
            colors: [Color.dashboardAmberSoft, Color.dashboardAmber],
            borderColor: Color.dashboardAmber,
            borderEdge: .all
        )
    ]
}

private struct ActivityItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let time: String
    let symbol: String
    let colors: [Color]
    let accent: Color

    static let sampleData = [
        ActivityItem(
            title: "Assignment submitted",
            subtitle: "Vocabulary Exercise - Set 2",
            time: "2 hours ago",
            symbol: "checkmark.circle.fill",
            colors: [Color.dashboardEmeraldSoft, Color.dashboardEmerald],
            accent: Color.dashboardEmerald
        ),
        ActivityItem(
            title: "New lesson available",
            subtitle: "Reading Comprehension",
            time: "Yesterday",
            symbol: "play.fill",
            colors: [Color.dashboardIndigo.opacity(0.82), Color.dashboardIndigo],
            accent: Color.dashboardIndigo
        )
    ]
}

private struct LessonItem: Identifiable {
    let id = UUID()
    let title: String
    let date: String
    let duration: String
    let isNew: Bool
    let isCompleted: Bool

    static let sampleData = [
        LessonItem(
            title: "Introduction to English Grammar",
            date: "Apr 10, 2026",
            duration: "48 min",
            isNew: true,
            isCompleted: false
        ),
        LessonItem(
            title: "Vocabulary Building",
            date: "Apr 8, 2026",
            duration: "42 min",
            isNew: false,
            isCompleted: true
        ),
        LessonItem(
            title: "Reading Comprehension Basics",
            date: "Apr 5, 2026",
            duration: "35 min",
            isNew: false,
            isCompleted: true
        )
    ]
}

private struct ScheduleItem: Identifiable {
    let id = UUID()
    let day: String
    let date: String
    let title: String
    let time: String
    let isLive: Bool
    let hasIndicator: Bool

    static let sampleData = [
        ScheduleItem(
            day: "Mon",
            date: "11",
            title: "Advanced Mathematics",
            time: "2:00 PM - 3:30 PM",
            isLive: true,
            hasIndicator: true
        ),
        ScheduleItem(
            day: "Wed",
            date: "13",
            title: "English Grammar",
            time: "10:00 AM - 11:30 AM",
            isLive: false,
            hasIndicator: false
        ),
        ScheduleItem(
            day: "Sat",
            date: "16",
            title: "Reading Practice",
            time: "9:00 AM - 10:30 AM",
            isLive: false,
            hasIndicator: true
        )
    ]
}

private struct AssignmentItem: Identifiable {
    let id = UUID()
    let title: String
    let dueDate: String
    let points: String
    let status: AssignmentStatus

    static let sampleData = [
        AssignmentItem(
            title: "Essay: My Favorite Book",
            dueDate: "Due Apr 15, 2026",
            points: "20 points",
            status: .pending
        ),
        AssignmentItem(
            title: "Grammar Quiz",
            dueDate: "Due Apr 13, 2026",
            points: "15 points",
            status: .pending
        ),
        AssignmentItem(
            title: "Vocabulary Exercise",
            dueDate: "Due Apr 10, 2026",
            points: "25 points",
            status: .submitted
        )
    ]
}

private enum AssignmentStatus {
    case pending
    case submitted

    var title: String {
        switch self {
        case .pending:
            return "PENDING"
        case .submitted:
            return "SUBMITTED"
        }
    }

    var accentColor: Color {
        switch self {
        case .pending:
            return Color.dashboardAmber
        case .submitted:
            return Color.dashboardEmerald
        }
    }

    func textColor(isDarkMode: Bool) -> Color {
        switch self {
        case .pending:
            return isDarkMode ? Color.dashboardAmberSoft : Color.dashboardAmber
        case .submitted:
            return isDarkMode ? Color.dashboardEmeraldSoft : Color.dashboardEmerald
        }
    }

    func backgroundColor(isDarkMode: Bool) -> Color {
        switch self {
        case .pending:
            return isDarkMode ? Color(red: 0.29, green: 0.18, blue: 0.06) : Color(red: 1.0, green: 0.94, blue: 0.80)
        case .submitted:
            return isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.82, green: 0.96, blue: 0.88)
        }
    }
}

private enum TutorSessionType: String, CaseIterable, Identifiable {
    case oneOnOne
    case smallGroup

    var id: String { rawValue }

    var title: String {
        switch self {
        case .oneOnOne:
            return "One-on-One"
        case .smallGroup:
            return "Small Group"
        }
    }

    var price: Int {
        switch self {
        case .oneOnOne:
            return 400
        case .smallGroup:
            return 200
        }
    }

    var duration: String {
        switch self {
        case .oneOnOne:
            return "60 min"
        case .smallGroup:
            return "90 min"
        }
    }

    var symbol: String {
        switch self {
        case .oneOnOne:
            return "person.fill"
        case .smallGroup:
            return "person.2.fill"
        }
    }
}

private struct TutorStep: Identifiable {
    let id: Int
    let number: Int
    let text: String

    static let sampleData = [
        TutorStep(id: 1, number: 1, text: "Choose your tutor"),
        TutorStep(id: 2, number: 2, text: "Select date & time"),
        TutorStep(id: 3, number: 3, text: "Make payment"),
        TutorStep(id: 4, number: 4, text: "Join at scheduled time")
    ]
}

private struct TutorItem: Identifiable {
    let id: Int
    let initials: String
    let name: String
    let subject: String
    let rating: Double
    let reviews: Int
    let experience: Int
    let availability: String
    let availableToday: Bool
    let avatarColor: Color

    static let sampleData = [
        TutorItem(
            id: 1,
            initials: "DKA",
            name: "Dr. Kofi Asante",
            subject: "English & Literature",
            rating: 4.9,
            reviews: 127,
            experience: 8,
            availability: "Available today",
            availableToday: true,
            avatarColor: Color.dashboardIndigo
        ),
        TutorItem(
            id: 2,
            initials: "PAD",
            name: "Prof. Amara Diop",
            subject: "Mathematics",
            rating: 4.8,
            reviews: 95,
            experience: 10,
            availability: "Available tomorrow",
            availableToday: false,
            avatarColor: Color.dashboardEmerald
        ),
        TutorItem(
            id: 3,
            initials: "MZK",
            name: "Ms. Zainab Kamara",
            subject: "Science & Chemistry",
            rating: 4.9,
            reviews: 84,
            experience: 6,
            availability: "Available today",
            availableToday: true,
            avatarColor: Color.dashboardAmber
        )
    ]
}

private struct UpcomingTutorSession: Identifiable {
    let id: Int
    let subject: String
    let tutor: String
    let date: String
    let time: String

    static let sampleData = [
        UpcomingTutorSession(
            id: 1,
            subject: "English Grammar",
            tutor: "Dr. Kofi Asante",
            date: "Thu, Apr 14",
            time: "4:00 PM"
        ),
        UpcomingTutorSession(
            id: 2,
            subject: "Mathematics",
            tutor: "Prof. Amara Diop",
            date: "Fri, Apr 15",
            time: "2:00 PM"
        )
    ]
}

private enum PaymentMethod: String, CaseIterable, Identifiable {
    case card
    case telebirr
    case paypal
    case manual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .card:
            return "Card Payment"
        case .telebirr:
            return "Telebirr"
        case .paypal:
            return "PayPal"
        case .manual:
            return "Manual Payment"
        }
    }

    var subtitle: String {
        switch self {
        case .card:
            return "Visa, Mastercard"
        case .telebirr:
            return "Mobile money"
        case .paypal:
            return "International"
        case .manual:
            return "Bank or cash"
        }
    }

    var symbol: String {
        switch self {
        case .card:
            return "creditcard.fill"
        case .telebirr:
            return "iphone"
        case .paypal:
            return "globe"
        case .manual:
            return "square.and.arrow.up"
        }
    }

    var payButtonSymbol: String {
        switch self {
        case .card:
            return "creditcard.fill"
        case .telebirr:
            return "iphone"
        case .paypal:
            return "globe"
        case .manual:
            return "square.and.arrow.up"
        }
    }

    var iconColor: Color {
        switch self {
        case .paypal:
            return .blue
        case .manual:
            return Color.dashboardIndigo
        default:
            return .white
        }
    }

    func iconBackground(isDarkMode: Bool) -> LinearGradient {
        switch self {
        case .card:
            return LinearGradient(colors: [Color.dashboardEmeraldSoft, Color.dashboardEmerald], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .telebirr:
            return LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .paypal:
            return LinearGradient(
                colors: isDarkMode ? [Color.blue.opacity(0.22), Color.blue.opacity(0.12)] : [Color.blue.opacity(0.14), Color.blue.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .manual:
            return LinearGradient(
                colors: isDarkMode ? [Color.dashboardIndigo.opacity(0.22), Color.dashboardIndigo.opacity(0.12)] : [Color.dashboardIndigo.opacity(0.12), Color.dashboardIndigo.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    func payButtonTitle(amount: String) -> String {
        switch self {
        case .card:
            return "PAY ETB \(amount)"
        case .telebirr:
            return "PAY WITH TELEBIRR ETB \(amount)"
        case .paypal:
            return "PAY WITH PAYPAL ETB \(amount)"
        case .manual:
            return "SUBMIT PAYMENT"
        }
    }
}

private struct PaymentHistoryItem: Identifiable {
    let id = UUID()
    let month: String
    let amount: String

    static let sampleData = [
        PaymentHistoryItem(month: "Mar 2026", amount: "1,200"),
        PaymentHistoryItem(month: "Feb 2026", amount: "1,200"),
        PaymentHistoryItem(month: "Jan 2026", amount: "1,200")
    ]
}

private struct HelpCategory: Identifiable {
    let id: String
    let label: String
    let symbol: String
    let color: Color

    static let sampleData = [
        HelpCategory(id: "payment", label: "Payment", symbol: "dollarsign.circle.fill", color: Color.dashboardEmerald),
        HelpCategory(id: "classes", label: "Classes", symbol: "video.fill", color: Color.dashboardIndigo),
        HelpCategory(id: "schedule", label: "Schedule", symbol: "calendar", color: Color.dashboardAmber),
        HelpCategory(id: "technical", label: "Technical", symbol: "wrench.and.screwdriver.fill", color: .red)
    ]
}

private enum TicketStatus {
    case inProgress
    case open
    case resolved

    var title: String {
        switch self {
        case .inProgress:
            return "IN PROGRESS"
        case .open:
            return "OPEN"
        case .resolved:
            return "RESOLVED"
        }
    }

    var symbol: String {
        switch self {
        case .inProgress:
            return "clock.fill"
        case .open:
            return "exclamationmark.circle.fill"
        case .resolved:
            return "checkmark.circle.fill"
        }
    }

    func foregroundColor(isDarkMode: Bool) -> Color {
        switch self {
        case .inProgress:
            return .secondary
        case .open:
            return Color.dashboardAmber
        case .resolved:
            return Color.dashboardEmerald
        }
    }

    func backgroundColor(isDarkMode: Bool) -> Color {
        switch self {
        case .inProgress:
            return isDarkMode ? Color(red: 0.18, green: 0.22, blue: 0.30) : Color(red: 0.94, green: 0.96, blue: 0.98)
        case .open:
            return isDarkMode ? Color(red: 0.24, green: 0.16, blue: 0.07) : Color(red: 1.0, green: 0.94, blue: 0.84)
        case .resolved:
            return isDarkMode ? Color(red: 0.05, green: 0.24, blue: 0.17) : Color(red: 0.84, green: 0.97, blue: 0.88)
        }
    }

    func borderColor(isDarkMode: Bool) -> Color {
        switch self {
        case .inProgress:
            return Color.primary.opacity(isDarkMode ? 0.12 : 0.10)
        case .open:
            return Color.dashboardAmber.opacity(0.38)
        case .resolved:
            return Color.dashboardEmerald.opacity(0.38)
        }
    }
}

private enum TicketPriority {
    case high
    case normal
}

private struct SupportTicket: Identifiable {
    let id: String
    let title: String
    let status: TicketStatus
    let priority: TicketPriority
    let updatedAt: String
    let detail: String

    static let sampleData = [
        SupportTicket(
            id: "2847",
            title: "Cannot access payment page",
            status: .inProgress,
            priority: .high,
            updatedAt: "2 hours ago",
            detail: "The payment page is being reviewed by support. Add any screenshots or details if the issue happens again."
        ),
        SupportTicket(
            id: "2835",
            title: "Class recording not playing",
            status: .open,
            priority: .normal,
            updatedAt: "1 day ago",
            detail: "Support has received your report and is checking the recording file for playback issues."
        ),
        SupportTicket(
            id: "2812",
            title: "Assignment deadline question",
            status: .resolved,
            priority: .normal,
            updatedAt: "3 days ago",
            detail: "Your tutor confirmed the deadline extension. This ticket has been marked resolved."
        )
    ]
}

private struct HelpQuestion: Identifiable {
    let id: String
    let question: String
    let answer: String

    static let sampleData = [
        HelpQuestion(
            id: "password",
            question: "How do I reset my password?",
            answer: "Go to Settings > Account > Change Password. You can also use the Forgot Password link on the login page to receive a reset link by email."
        ),
        HelpQuestion(
            id: "replays",
            question: "When are replays available?",
            answer: "Class recordings are typically available within 2-4 hours after the live session ends. You can find them in My Lessons."
        ),
        HelpQuestion(
            id: "assignments",
            question: "How to submit assignments?",
            answer: "Navigate to the Tasks section, select your assignment, and tap Submit. You can upload files or type your response directly."
        )
    ]
}

private struct MoreItem: Identifiable {
    let id = UUID()
    let kind: MoreItemKind
    let title: String
    let symbol: String
    let badge: String?
    let iconColor: Color

    func iconBackground(isDarkMode: Bool, isActive: Bool) -> Color {
        if isActive {
            return isDarkMode ? Color(red: 0.29, green: 0.18, blue: 0.06) : Color(red: 1.0, green: 0.94, blue: 0.80)
        }

        return isDarkMode ? Color(red: 0.18, green: 0.22, blue: 0.30) : Color(red: 0.94, green: 0.96, blue: 0.98)
    }

    static let sampleData = [
        MoreItem(
            kind: .group,
            title: "My Group",
            symbol: "person.3.fill",
            badge: "5",
            iconColor: Color.dashboardIndigo
        ),
        MoreItem(
            kind: .payment,
            title: "Payment",
            symbol: "creditcard.fill",
            badge: nil,
            iconColor: Color.dashboardAmber
        ),
        MoreItem(
            kind: .tutor,
            title: "Get a Tutor",
            symbol: "person.badge.plus.fill",
            badge: nil,
            iconColor: Color.dashboardIndigo
        ),
        MoreItem(
            kind: .support,
            title: "Help & Support",
            symbol: "questionmark.circle.fill",
            badge: nil,
            iconColor: Color.dashboardIndigo
        ),
        MoreItem(
            kind: .profile,
            title: "Profile",
            symbol: "person.fill",
            badge: nil,
            iconColor: Color.dashboardIndigo
        )
    ]
}

private enum MoreItemKind: Equatable {
    case group
    case payment
    case tutor
    case support
    case profile
}

private struct GroupChatMessage: Identifiable {
    let id = UUID()
    let sender: String
    let initials: String
    let content: String
    let time: String
    let isTeacher: Bool
    let isYou: Bool

    static let sampleData = [
        GroupChatMessage(
            sender: "Dr. Kofi Asante",
            initials: "DKA",
            content: "Good morning! Today's recording is available in My Lessons.",
            time: "10:30 AM",
            isTeacher: true,
            isYou: false
        ),
        GroupChatMessage(
            sender: "Abena",
            initials: "AM",
            content: "Thank you! Will watch it today.",
            time: "10:35 AM",
            isTeacher: false,
            isYou: true
        ),
        GroupChatMessage(
            sender: "Kofi Mensah",
            initials: "KM",
            content: "Can someone share their notes from chapter 2?",
            time: "10:42 AM",
            isTeacher: false,
            isYou: false
        )
    ]
}

private enum BorderEdge {
    case leading
    case trailing
    case all
}

private struct HapticButton<Label: View>: View {
    let action: () -> Void
    private let label: () -> Label

    init(action: @escaping () -> Void, @ViewBuilder label: @escaping () -> Label) {
        self.action = action
        self.label = label
    }

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            label()
        }
    }
}

private struct VisualEffectBlur: UIViewRepresentable {
    let style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

private struct HeaderIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .background(.white.opacity(configuration.isPressed ? 0.25 : 0.12), in: Circle())
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
    }
}

private struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

private extension View {
    func paymentFieldStyle(isDarkMode: Bool) -> some View {
        self
            .padding(.horizontal, 14)
            .frame(minHeight: 52)
            .background(
                isDarkMode ? Color(red: 0.18, green: 0.22, blue: 0.30) : Color(red: 0.94, green: 0.96, blue: 0.98),
                in: RoundedRectangle(cornerRadius: 15)
            )
    }

    func paymentFormCard(isDarkMode: Bool) -> some View {
        self
            .padding(18)
            .background(Color.cardBackground(isDarkMode), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.primary.opacity(isDarkMode ? 0.12 : 0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(isDarkMode ? 0.14 : 0.06), radius: 10, x: 0, y: 6)
    }
}

private extension Color {
    static let dashboardIndigo = Color(red: 0.31, green: 0.28, blue: 0.78)
    static let dashboardEmerald = Color(red: 0.20, green: 0.82, blue: 0.56)
    static let dashboardEmeraldSoft = Color(red: 0.43, green: 0.92, blue: 0.72)
    static let dashboardAmber = Color(red: 0.96, green: 0.60, blue: 0.14)
    static let dashboardAmberSoft = Color(red: 0.98, green: 0.75, blue: 0.28)

    static func cardBackground(_ isDarkMode: Bool) -> Color {
        isDarkMode ? Color(red: 0.10, green: 0.13, blue: 0.20) : Color.white
    }
}

#Preview {
    ContentView()
}
