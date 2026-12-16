# Imprint, by Mudra

*See what you made possible.*

A prototype impact dashboard for [Mudra](https://www.instagram.com/mudra_ap/), a small volunteer-run initiative that sets up science and computer labs and runs classes in government schools in Tirupati, Andhra Pradesh.

A small NGO already runs on WhatsApp. Imprint turns that into three things:

- **For everyone:** a public impact story, split into what we build (labs) and what we run (classes)
- **For each donor and volunteer:** a personal page, sent as a link, showing what their contribution became
- **For the team:** WhatsApp chat import, weekly to-dos, targets vs achievement, and insights

## Try it

Download `index.html` and open it in a browser. There is no build step. Fonts and JSZip load from CDNs.

The team view is hidden: **tap the logo five times.**

## How AI is used

An exported WhatsApp chat is parsed in the browser, phone numbers are stripped, and Claude extracts donations and classes for a human to review. Nothing is saved until confirmed. Live AI works when the page runs as a Claude artifact. Opened locally, the sample chat uses a saved reading.

## What this prototype is not

- History, donors, messages, volunteers and targets are sample data. Locations outside Tirupati are imagined.
- There is no backend. State is stored in the viewer's browser.
- The team view is hidden, not secured, and personal links are guessable. A real version needs auth, a database and random links.

Built with Claude Code for the 10x Impact Labs AI Changemaker programme.
