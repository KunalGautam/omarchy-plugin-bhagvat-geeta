import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "GitaData.js" as GitaModel

Panel {
  id: root
  moduleName: "bhagavad-gita"
  ipcTarget: "bhagavad-gita"
  manageIpc: false

  property var anchorItem: null
  property bool openedFromHotkey: false
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  property var allVerses: GitaModel.getAllVerses()
  property int selectedChapterIndex: 0
  property int selectedVerseIndex: 0
  property var currentVerse: null
  property string activeLanguageTab: "both"

  function open() {
    openedFromHotkey = false
    setCenterHoverRevealSuppressed(false)
    root.controller.show()
    initUi()
    Qt.callLater(function() {
      if (root.opened) setCenterHoverRevealSuppressed(true)
    })
  }

  function openFromHotkey() {
    openedFromHotkey = true
    root.controller.show()
    initUi()
    Qt.callLater(function() {
      if (root.opened) setCenterHoverRevealSuppressed(true)
    })
  }

  function close() {
    setCenterHoverRevealSuppressed(false)
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function setCenterHoverRevealSuppressed(value) {
    if (root.bar && "centerHoverRevealSuppressed" in root.bar)
      root.bar.centerHoverRevealSuppressed = value
  }

  Component.onCompleted: {
    initUi()
  }

  function initUi() {
    if (!root.allVerses || root.allVerses.length === 0) {
      root.allVerses = GitaModel.getAllVerses()
    }
    updateChapterModel()
    updateVerseModel()
    loadSelectedVerse()
  }

  function updateChapterModel() {
    var list = []
    var chs = GitaModel.getChapters()
    for (var i = 0; i < chs.length; i++) {
      list.push("Ch " + chs[i].number + ": " + chs[i].name_hi)
    }
    chapterCombo.model = list
    chapterCombo.currentIndex = root.selectedChapterIndex
  }

  function updateVerseModel() {
    var chNum = root.selectedChapterIndex + 1
    var verses = GitaModel.getVersesForChapter(chNum)
    var list = []
    for (var i = 0; i < verses.length; i++) {
      list.push("Verse " + verses[i].verse_number)
    }
    verseCombo.model = list
    if (root.selectedVerseIndex >= list.length) {
      root.selectedVerseIndex = 0
    }
    verseCombo.currentIndex = root.selectedVerseIndex
  }

  function loadSelectedVerse() {
    var chNum = root.selectedChapterIndex + 1
    var verses = GitaModel.getVersesForChapter(chNum)
    if (verses.length > root.selectedVerseIndex) {
      root.currentVerse = verses[root.selectedVerseIndex]
    } else if (verses.length > 0) {
      root.currentVerse = verses[0]
    }
  }

  function prevVerse() {
    if (root.selectedVerseIndex > 0) {
      root.selectedVerseIndex--
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    } else if (root.selectedChapterIndex > 0) {
      root.selectedChapterIndex--
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      var chNum = root.selectedChapterIndex + 1
      var verses = GitaModel.getVersesForChapter(chNum)
      root.selectedVerseIndex = Math.max(0, verses.length - 1)
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    }
  }

  function nextVerse() {
    var chNum = root.selectedChapterIndex + 1
    var verses = GitaModel.getVersesForChapter(chNum)
    if (root.selectedVerseIndex < verses.length - 1) {
      root.selectedVerseIndex++
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    } else if (root.selectedChapterIndex < 17) {
      root.selectedChapterIndex++
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      root.selectedVerseIndex = 0
      verseCombo.currentIndex = 0
      loadSelectedVerse()
    }
  }

  function randomVerse() {
    if (root.allVerses && root.allVerses.length > 0) {
      var randIdx = Math.floor(Math.random() * root.allVerses.length)
      var v = root.allVerses[randIdx]
      root.selectedChapterIndex = v.chapter_number - 1
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      var chVerses = GitaModel.getVersesForChapter(v.chapter_number)
      for (var i = 0; i < chVerses.length; i++) {
        if (String(chVerses[i].verse_number) === String(v.verse_number)) {
          root.selectedVerseIndex = i
          verseCombo.currentIndex = i
          break
        }
      }
      root.currentVerse = v
    }
  }

  IpcHandler {
    target: root.ipcTarget

    function open(): void { root.openFromHotkey() }
    function close(): void { root.close() }
    function show(): void { root.openFromHotkey() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(620))
    contentHeight: panel.fittedContentHeight(Style.space(640))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Item {
        anchors.fill: parent
        implicitWidth: panel.contentWidth
        implicitHeight: panel.contentHeight

        Rectangle {
          anchors.fill: parent
          color: "#16171E"
          radius: 8
          clip: true

          ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.space(12)
            spacing: Style.space(10)

            // Header
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)

              Text {
                text: "ॐ श्रीमद्भगवद्गीता"
                color: "#FBBF24"
                font.pixelSize: 18
                font.bold: true
              }

              Item { Layout.fillWidth: true }

              Button {
                text: "🎲 Random"
                onClicked: root.randomVerse()
              }

              Row {
                spacing: 2
                Repeater {
                  model: [
                    { id: "both", label: "All" },
                    { id: "hindi", label: "हिंदी" },
                    { id: "english", label: "En" }
                  ]
                  delegate: Rectangle {
                    width: 44
                    height: 24
                    radius: 4
                    color: root.activeLanguageTab === modelData.id ? "#D97706" : "#20212C"
                    Text {
                      anchors.centerIn: parent
                      text: modelData.label
                      color: root.activeLanguageTab === modelData.id ? "#FFFFFF" : "#94A3B8"
                      font.pixelSize: 11
                      font.bold: root.activeLanguageTab === modelData.id
                    }
                    MouseArea {
                      anchors.fill: parent
                      cursorShape: Qt.PointingHandCursor
                      onClicked: root.activeLanguageTab = modelData.id
                    }
                  }
                }
              }
            }

            // Controls: Chapter & Verse Dropdowns
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)

              ComboBox {
                id: chapterCombo
                Layout.fillWidth: true
                onActivated: function(index) {
                  root.selectedChapterIndex = index
                  root.selectedVerseIndex = 0
                  root.updateVerseModel()
                  root.loadSelectedVerse()
                }
              }

              ComboBox {
                id: verseCombo
                width: Style.space(110)
                onActivated: function(index) {
                  root.selectedVerseIndex = index
                  root.loadSelectedVerse()
                }
              }

              Button {
                text: "◀"
                onClicked: root.prevVerse()
              }

              Button {
                text: "▶"
                onClicked: root.nextVerse()
              }
            }

            // Scrollable Content
            ScrollView {
              Layout.fillWidth: true
              Layout.fillHeight: true
              clip: true
              contentWidth: availableWidth

              ColumnLayout {
                width: parent.width
                spacing: Style.space(10)

                // Badges
                RowLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(6)

                  Rectangle {
                    color: "#B45309"
                    radius: 4
                    implicitWidth: refText.implicitWidth + 12
                    implicitHeight: 22
                    Text {
                      id: refText
                      anchors.centerIn: parent
                      text: root.currentVerse ? root.currentVerse.reference : "Bg. 1.1"
                      color: "#FEF3C7"
                      font.pixelSize: 11
                      font.bold: true
                    }
                  }

                  Rectangle {
                    color: "#1E293B"
                    radius: 4
                    implicitWidth: speakerText.implicitWidth + 12
                    implicitHeight: 22
                    Text {
                      id: speakerText
                      anchors.centerIn: parent
                      text: root.currentVerse ? "Speaker: " + root.currentVerse.speaker + " (" + root.currentVerse.speaker_hindi + ")" : ""
                      color: "#CBD5E1"
                      font.pixelSize: 11
                    }
                  }
                }

                // Sanskrit Devanagari Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#1B1C26"
                  radius: 6
                  border.color: "#303245"
                  border.width: 1
                  implicitHeight: devCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: devCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 4

                    Text {
                      text: "संस्कृत मूल श्लोक"
                      color: "#F59E0B"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.devanagari : ""
                      color: "#FDE68A"
                      font.pixelSize: 15
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.verse_text : ""
                      color: "#94A3B8"
                      font.pixelSize: 12
                      font.italic: true
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // Saral Lipyantaran Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#19202E"
                  radius: 6
                  border.color: "#25344D"
                  border.width: 1
                  implicitHeight: saralCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: saralCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 4

                    Text {
                      text: "सरल लिप्यंतरण (Easy Pronunciation)"
                      color: "#38BDF8"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.saral_lipiyantaran : ""
                      color: "#E0F2FE"
                      font.pixelSize: 14
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // ELI5 Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#18241F"
                  radius: 6
                  border.color: "#224A37"
                  border.width: 1
                  implicitHeight: eliCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: eliCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "💡 ELI5 (सरल भावार्थ / Summary)"
                      color: "#4ADE80"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "english"
                      text: root.currentVerse ? root.currentVerse.eli5_hindi : ""
                      color: "#DCFCE7"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "hindi"
                      text: root.currentVerse ? root.currentVerse.eli5_english : ""
                      color: "#DCFCE7"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // Translation Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#1C1C24"
                  radius: 6
                  border.color: "#2E2F3E"
                  border.width: 1
                  implicitHeight: transCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: transCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "अनुवाद / Translation"
                      color: "#FB923C"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "english"
                      text: root.currentVerse ? root.currentVerse.translation_hindi : ""
                      color: "#F8FAFC"
                      font.pixelSize: 13
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "hindi"
                      text: root.currentVerse ? root.currentVerse.translation_english : ""
                      color: "#F8FAFC"
                      font.pixelSize: 13
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // Purport Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#181920"
                  radius: 6
                  border.color: "#282935"
                  border.width: 1
                  implicitHeight: purpCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: purpCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "तात्पर्य / Purport"
                      color: "#E879F9"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "english"
                      text: root.currentVerse ? root.currentVerse.purport_hindi : ""
                      color: "#F1F5F9"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                    Text {
                      Layout.fillWidth: true
                      visible: root.activeLanguageTab !== "hindi"
                      text: root.currentVerse ? root.currentVerse.purport_english : ""
                      color: "#F1F5F9"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                Item { height: 10 }
              }
            }
          }
        }
      }
    }
  }
}
