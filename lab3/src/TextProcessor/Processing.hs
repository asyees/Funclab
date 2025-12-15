{-# LANGUAGE OverloadedStrings #-}
module TextProcessor.Processing where

import TextProcessor.Types (TextWord(TextWord), wordToText)
import Data.Text (Text)
import qualified Data.Text as T
import Data.List (sortBy)
import Data.Char (toLower, isLetter, isPunctuation, isSpace)

-- Normalize text: replace tabs and multiple spaces with single space
normalizeText :: Text -> Text
normalizeText = T.intercalate " " . filter (not . T.null) . T.split isWhitespace
  where
    isWhitespace :: Char -> Bool
    isWhitespace c = c == ' ' || c == '\t' || c == '\n' || c == '\r'

-- Extract words from text (removing punctuation)
extractWords :: Text -> [TextWord]
extractWords text = map TextWord $ filter (not . T.null) $ T.words cleanedText
  where
    -- Remove punctuation and keep only letters and digits
    cleanedText = T.map (\c -> if isLetter c || isSpace c || c == '\'' then c else ' ') text

-- Count occurrences of a specific letter (case-insensitive) in a word
countLetterInWord :: Char -> TextWord -> Int
countLetterInWord letter (TextWord wordText) =
    T.length $ T.filter ((== toLower letter) . toLower) wordText

-- Sort words by:
-- 1. Increasing count of the given letter
-- 2. Alphabetically if counts are equal
sortWordsByLetterCount :: Char -> [TextWord] -> [TextWord]
sortWordsByLetterCount letter words =
    sortBy compareWords words
  where
    compareWords w1 w2 =
        let count1 = countLetterInWord letter w1
            count2 = countLetterInWord letter w2
        in case compare count1 count2 of
            EQ -> compare (wordToText w1) (wordToText w2)  -- Alphabetical if counts equal
            other -> other

-- Process text file: normalize and sort words
processTextFile :: Char -> Text -> [TextWord]
processTextFile letter text =
    let normalized = normalizeText text
        words = extractWords normalized
        sorted = sortWordsByLetterCount letter words
    in sorted

-- Format output: display sorted words with their letter counts
formatSortedWords :: Char -> [TextWord] -> Text
formatSortedWords letter words =
    T.unlines $ map formatWord words
  where
    formatWord w = 
        let count = countLetterInWord letter w
            wordStr = wordToText w
        in T.pack $ T.unpack wordStr ++ " (" ++ show count ++ " occurrences of '" ++ [letter] ++ "')"

