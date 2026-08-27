# Bhagavad Gita Explorer - Omarchy Plugin

A comprehensive Omarchy Quattro desktop shell plugin that allows you to explore all 18 chapters and 700 verses of the Bhagavad Gita directly from your Omarchy bar and panel.

## Features

- **Dropdown Navigation**: Select any of the 18 chapters and dynamically choose any verse.
- **Next / Previous / Random Controls**: Effortlessly traverse through verses or discover a daily random verse.
- **Language Filter Tabs**: View **All/Both**, **हिंदी**, or **English**.
- **Complete Verse Details**:
  - **Speaker Tags**: Identifies who is speaking (`Dhritarashtra`, `Sanjaya`, `Arjuna`, `Lord Krishna` / `धृतराष्ट्र`, `संजय`, `अर्जुन`, `श्री भगवान`).
  - **Sanskrit Devanagari**: Original verse text in clear Devanagari script.
  - **IAST Transliteration**: Standard Romanized pronunciation.
  - **सरल लिप्यंतरण (Easy Pronunciation Breakdown)**: Phonetically segmented words for smooth chanting and reading.
  - **ELI5 (Explain Like I'm 5)**: Intuitive, accessible explanations in pure Hindi and English.
  - **Word-by-Word Synonyms**: Sanskrit-to-Hindi and Sanskrit-to-English meanings.
  - **Full Translations**: Complete Hindi and English translations.
  - **In-Depth Purports**: Canonical commentaries and purports in Hindi and English.

## Plugin Structure

```
bhagavad-gita-plugin/
├── manifest.json       # Omarchy Quattro plugin contract (schema v1)
├── BarWidget.qml       # Omarchy topbar widget item (with ॐ icon & active reference)
├── Panel.qml           # Floating details panel with Chapter & Verse dropdowns
├── GitaModel.js        # Data loader and navigation helper module
├── gita_data.json      # Complete self-contained Bhagavad Gita dataset
├── preview.html        # Interactive live preview matching Omarchy UI
└── README.md           # Documentation and usage guide
```

## Installation & Development on Omarchy

To install this plugin locally in your user-owned Omarchy plugins directory:

```bash
# 1. Create plugin directory in your Omarchy config folder
mkdir -p ~/.config/omarchy/plugins/bhagavad-gita

# 2. Copy the plugin files into the directory
cp -r /home/kunal/Work/Data/bhagavad-gita-plugin/* ~/.config/omarchy/plugins/bhagavad-gita/

# 3. Rescan Omarchy plugins to discover the new widget
omarchy-shell shell rescanPlugins
```

## Interactive Web Preview

To test or preview the plugin UI in any browser:

```bash
cd /home/kunal/Work/Data/bhagavad-gita-plugin
python3 -m http.server 8080
# Open http://localhost:8080/preview.html
```
