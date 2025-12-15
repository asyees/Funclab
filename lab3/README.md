# Lab 3: Text Processor

A Haskell application for processing textbook text files with custom types and word sorting functionality.

## Description

This application processes programming textbook text files with:
- **Custom types**: Symbol, TextWord, Sentence, Punctuation mark
- **Text normalization**: Replaces tabs and multiple spaces with a single space
- **Word sorting**: Sorts words by:
  1. Increasing count of a specified letter (case-insensitive)
  2. Alphabetically if counts are equal

## Prerequisites (Mac)

1. **Install GHC and Cabal**:
   ```bash
   brew install ghc cabal-install
   ```

2. **Install required libraries** (usually included):
   ```bash
   cabal update
   ```

## Setup

No additional setup required. A sample `textbook.txt` file is included for testing.

## Build

```bash
cd lab3
cabal build
```

## Run

```bash
cabal run text-processor -- textbook.txt <letter>
```

Where `<letter>` is a single character to count and sort by.

**Example**:
```bash
cabal run text-processor -- textbook.txt a
```

This will sort all words by increasing count of letter 'a', then alphabetically.

## Output Format

The program displays:
- A header indicating which letter is being sorted by
- Each word with its count of the specified letter

Example output:
```
=== Words sorted by count of letter 'a' (ascending), then alphabetically ===

Higher (0 occurrences of 'a')
In (0 occurrences of 'a')
It (0 occurrences of 'a')
...
Haskell (1 occurrences of 'a')
Functional (1 occurrences of 'a')
...
application (2 occurrences of 'a')
approach (2 occurrences of 'a')
...
mathematical (3 occurrences of 'a')
```

## Custom Types

- **Symbol**: Represents a character (Letter, Digit, or Other)
- **TextWord**: A text word
- **Punctuation**: Punctuation marks (Comma, Period, Exclamation, etc.)
- **Sentence**: A sentence containing words and punctuation elements
- **ProcessedText**: The processed text structure

## Text Processing

- Tabs and multiple consecutive spaces are replaced with a single space
- Words are extracted by splitting on whitespace
- Letter counting is case-insensitive

## Troubleshooting

- **Build errors**: Run `cabal update` first
- **File not found**: Ensure the text file path is correct
- **Invalid letter**: The letter argument must be a single character
