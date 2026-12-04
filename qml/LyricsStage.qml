import QtQuick

// LyricsStage — lyrics for the full player's Now Playing pane.
// Under the album art, the song's words slide right to left. The word being sung
// drops out of that strip, big, into the middle of the pane, then floats back
// up into its spot in the strip when the next word drops.
//
// lrclib only times whole lines, so each line's words are spread over the
// line by syllables.
Item {
  id: stage

  property var lines: []              // [{ time, text }] from the service
  property real position: 0           // play position the service reports, seconds
  property bool playing: false
  property bool active: visible
  property color foreground: "white"
  property color accent: "white"
  property color muted: "gray"
  property string fontFamily: ""
  property real tickerHeight: 34      // the strip of words
  property real tickerY: 0            // where the strip sits (under the album art)
  property real bigCenterY: height / 2 // where the big word sits
  property int bigSize: 64
  property int tickerSize: 18
  // First word drawn in the strip. The window stays put while the sung word
  // moves inside it, and recenters when the sung word walks off the end.
  property int windowAnchor: 0
  property bool holdFade: false
  property int playedIndex: -1

  FontMetrics {
    id: tickerMetrics
    font.family: stage.fontFamily
    font.pixelSize: stage.tickerSize
  }

  // ── Words with estimated times ────────────────
  // Rough syllable count: groups of vowels (a trailing silent e doesn't count).
  function syllables(word) {
    var w = String(word).toLowerCase().replace(/[^a-z]/g, "")
    if (!w) return 1
    var n = (w.replace(/e$/, "").match(/[aeiouy]+/g) || []).length
    return Math.max(1, n)
  }
  readonly property var words: {
    // Reading the font here rebuilds the measured strip when it changes.
    var measuredSize = Math.max(1, tickerMetrics.font.pixelSize)
    // Read the family so a font change rebuilds these widths.
    void String(tickerMetrics.font.family || "")
    var out = []
    var gap = 14
    var maxWords = 2000
    var maxPerLine = 24
    var maxChars = 40
    var linesIn = lines
    for (var i = 0; i < linesIn.length && out.length < maxWords; i++) {
      var t = Number(linesIn[i].time)
      if (!isFinite(t)) continue
      var end = i + 1 < linesIn.length ? Number(linesIn[i + 1].time) : t + 4
      if (!isFinite(end) || end < t) end = t + 4
      var parts = String(linesIn[i].text || "").split(/\s+/).filter(function(w) { return w !== "" })
      if (!parts.length) { out.push({ text: "♪", time: t, line: i }); continue }
      if (parts.length > maxPerLine) parts.length = maxPerLine
      var kept = []
      for (var p = 0; p < parts.length && out.length + kept.length < maxWords; p++) {
        var piece = parts[p]
        if (piece.length > maxChars) piece = piece.substring(0, maxChars)
        if (piece) kept.push(piece)
      }
      if (!kept.length) continue
      // Spread the words over the whole line, by syllables (singers hold long
      // words longer). A line followed by a long instrumental gap stops after
      // a sensible singing time instead of stretching into the gap.
      var syl = kept.map(stage.syllables)
      var total = 0
      for (var s = 0; s < syl.length; s++) total += syl[s]
      var span = Math.min((end - t) * 0.92, Math.max(1.0, total * 0.42 + 0.8))
      var at = t
      for (var k = 0; k < kept.length && out.length < maxWords; k++) {
        out.push({ text: kept[k], time: at, line: i })
        at += span * syl[k] / total
      }
    }
    var cursor = 0
    for (var n = 0; n < out.length; n++) {
      var width = Math.ceil(tickerMetrics.advanceWidth(out[n].text))
      if (!(width > 0))
        width = Math.max(1, Math.ceil(out[n].text.length * measuredSize * 0.5))
      out[n].x = cursor
      out[n].center = cursor + width / 2
      cursor += width + gap
    }
    return out
  }

  // Smooth position between the service's reports.
  // A report a hair behind our running clock is ignored (it would step the
  // word back); a real jump (seek, new song) is taken as is.
  property real smooth: 0
  property real base: 0
  property real stamp: 0
  onPositionChanged: {
    var est = playing ? base + (Date.now() - stamp) / 1000 : smooth
    base = (position < est && est - position < 0.8) ? est : position
    stamp = Date.now()
    smooth = base
  }
  // pause/resume: the clock picks up where it stopped
  onPlayingChanged: { base = smooth; stamp = Date.now() }
  Timer {
    interval: 40
    repeat: true
    running: stage.active && stage.playing && stage.words.length > 0
    onTriggered: stage.smooth = stage.base + (Date.now() - stage.stamp) / 1000
  }

  // Last index whose time is <= t. One step forward during playback, binary
  // search when the playhead jumps. The 40 ms clock must not walk the list.
  function indexAt(t) {
    var w = words
    var n = w.length
    if (n === 0) return -1
    var i = playedIndex
    if (i >= 0 && i < n && w[i].time <= t && (i + 1 === n || w[i + 1].time > t))
      return i
    if (i >= 0 && i + 1 < n && w[i + 1].time <= t && (i + 2 === n || w[i + 2].time > t))
      return i + 1
    var lo = 0
    var hi = n - 1
    var ans = -1
    while (lo <= hi) {
      var mid = (lo + hi) >> 1
      if (w[mid].time <= t) { ans = mid; lo = mid + 1 }
      else hi = mid - 1
    }
    return ans
  }
  // Not a binding: indexAt remembers the last hit, and a binding that both
  // read and wrote that hit looped. The clock calls retarget() instead.
  property int current: -1
  function retarget() {
    var next = indexAt(smooth + 0.05)
    if (next !== current) current = next
  }
  onSmoothChanged: retarget()

  function wordCenter(i) {
    var w = words
    if (!w || i < 0 || i >= w.length) return 0
    return w[i].center
  }
  // Where word i sits on screen (stage coordinates) once the strip is
  // centered on word c. Words outside the drawn window have no item; a jump
  // that far shows the new word instead of flying it in.
  function slotX(i, c) { return width / 2 + wordCenter(i) - wordCenter(Math.max(0, c)) }

  function placeWindow(c) {
    var n = words.length
    var span = 49
    if (n <= 0) {
      if (windowAnchor !== 0) windowAnchor = 0
      return
    }
    var start = windowAnchor
    if (start < 0 || start >= n) start = 0
    var end = Math.min(n, start + span)
    if (c >= start && c < end) {
      if (start !== windowAnchor) windowAnchor = start
      return
    }
    var next = 0
    if (c >= 0) {
      next = Math.max(0, c - 24)
      if (next > n - span) next = Math.max(0, n - span)
    }
    if (next !== windowAnchor) {
      holdFade = true
      windowAnchor = next
      Qt.callLater(function() { stage.holdFade = false })
    }
  }

  readonly property real tickerMid: tickerY + tickerHeight / 2

  Item {
    id: tickerClip
    y: stage.tickerY
    width: parent.width
    height: stage.tickerHeight
    clip: true

    Item {
      id: row
      height: parent.height
      x: stage.words.length ? stage.width / 2 - stage.wordCenter(Math.max(0, stage.current)) : 0
      Behavior on x {
        enabled: !stage.jumped
        NumberAnimation { duration: 380; easing.type: Easing.InOutQuad }
      }
      // 24 behind the sung word and 24 ahead. Each word keeps the x it was
      // measured at, so the strip slides by moving this item, not by rebuilding it.
      Repeater {
        model: 49
        Text {
          required property int index
          readonly property int wi: stage.windowAnchor + index
          readonly property bool live: wi >= 0 && wi < stage.words.length
          x: live ? stage.words[wi].x : 0
          anchors.verticalCenter: parent.verticalCenter
          visible: live
          text: live ? stage.words[wi].text : ""
          textFormat: Text.PlainText
          color: stage.foreground
          readonly property int dist: live ? Math.abs(wi - stage.current) : 0
          opacity: !live || wi === stage.current ? 0 : Math.max(0.15, (wi < stage.current ? 0.55 : 0.9) - dist * 0.045)
          font.family: stage.fontFamily
          font.pixelSize: stage.tickerSize
          Behavior on opacity {
            enabled: !stage.holdFade && !stage.jumped
            NumberAnimation { duration: 260; easing.type: Easing.InOutQuad }
          }
        }
      }
    }

  }

  // ── The big word (two that take turns) ────────
  // One drops down from the strip; the other, the word before, floats back up.
  property bool jumped: false
  property int lastWord: -1
  property bool useA: true

  component Flyer: Text {
    id: f
    property real cx: 0
    property real cy: 0
    property real s: 1
    x: cx - width / 2
    y: cy - height / 2
    scale: s
    opacity: 0
    textFormat: Text.PlainText
    color: stage.accent
    font.family: stage.fontFamily
    font.pixelSize: stage.bigSize
    font.bold: true
    function drop(word, fromX) {
      text = word
      dropAnim.stop(); riseAnim.stop()
      dropAnim.fromX = fromX
      dropAnim.start()
    }
    function rise(toX) {
      if (opacity <= 0) return
      dropAnim.stop()
      riseAnim.toX = toX
      riseAnim.start()
    }
    function hide() { dropAnim.stop(); riseAnim.stop(); opacity = 0 }
    function show(word) { dropAnim.stop(); riseAnim.stop(); text = word; cx = stage.width / 2; cy = stage.bigCenterY; s = 1; opacity = 1 }
    ParallelAnimation {
      id: dropAnim
      property real fromX: 0
      NumberAnimation { target: f; property: "cx"; from: dropAnim.fromX; to: stage.width / 2; duration: 320; easing.type: Easing.OutCubic }
      NumberAnimation { target: f; property: "cy"; from: stage.tickerMid; to: stage.bigCenterY; duration: 320; easing.type: Easing.OutCubic }
      NumberAnimation { target: f; property: "s"; from: stage.tickerSize / stage.bigSize; to: 1; duration: 320; easing.type: Easing.OutCubic }
      NumberAnimation { target: f; property: "opacity"; from: 0.6; to: 1; duration: 160 }
    }
    ParallelAnimation {
      id: riseAnim
      property real toX: 0
      NumberAnimation { target: f; property: "cx"; to: riseAnim.toX; duration: 340; easing.type: Easing.InOutQuad }
      NumberAnimation { target: f; property: "cy"; to: stage.tickerMid; duration: 340; easing.type: Easing.InOutQuad }
      NumberAnimation { target: f; property: "s"; to: stage.tickerSize / stage.bigSize; duration: 340; easing.type: Easing.InOutQuad }
      // fades early so it doesn't tangle with the word dropping in
      NumberAnimation { target: f; property: "opacity"; to: 0; duration: 200; easing.type: Easing.OutQuad }
    }
  }
  Flyer { id: flyA }
  Flyer { id: flyB }

  onCurrentChanged: {
    playedIndex = current
    placeWindow(current)
    Qt.callLater(stage.step)
  }
  function step() {
    var c = current, p = lastWord
    lastWord = c
    var a = useA ? flyA : flyB, b = useA ? flyB : flyA
    if (c < 0 || !words.length) { flyA.hide(); flyB.hide(); return }
    // a seek, a new song, or a word that isn't drawn in the strip: no flying
    var inStrip = function(i) {
      return i >= stage.windowAnchor && i < stage.windowAnchor + 49 && i < stage.words.length
    }
    if (p < 0 || c < p || c - p > 3 || !inStrip(p) || !inStrip(c)) {
      jumped = true
      b.hide(); a.show(words[c].text)
      useA = !useA
      Qt.callLater(function() { stage.jumped = false })
      return
    }
    // the word that was big floats back up to its spot (left of center now)
    b.rise(slotX(p, c))
    // the new word drops from its spot in the strip (it was right of center)
    a.drop(words[c].text, slotX(c, p))
    useA = !useA
  }
  onWordsChanged: {
    holdFade = true
    windowAnchor = 0
    playedIndex = -1
    lastWord = -1
    flyA.hide()
    flyB.hide()
    retarget()
    placeWindow(current)
    Qt.callLater(function() { stage.holdFade = false })
  }
}
