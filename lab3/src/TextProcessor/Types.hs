{-# LANGUAGE OverloadedStrings #-}
module TextProcessor.Types where

import Data.Text (Text)
import qualified Data.Text as T

-- Символ (Symbol)
data Symbol = Letter Char
            | Digit Char
            | OtherChar Char
            deriving (Show, Eq, Ord)

-- Слово (Word)
newtype TextWord = TextWord Text
    deriving (Show, Eq, Ord)

-- Розділовий знак (Punctuation mark)
data Punctuation = Comma
                 | Period
                 | Exclamation
                 | Question
                 | Colon
                 | Semicolon
                 | Dash
                 | Quotation
                 | OtherPunct Char
                 deriving (Show, Eq, Ord)

-- Пропозиція (Sentence)
data Sentence = Sentence [SentenceElement]
    deriving (Show, Eq)

data SentenceElement = WordElement TextWord
                     | PunctuationElement Punctuation
                     | Whitespace
                     deriving (Show, Eq)

-- Текст (Text)
data ProcessedText = ProcessedText [Sentence]
    deriving (Show, Eq)

-- Helper functions to convert between types
charToSymbol :: Char -> Symbol
charToSymbol c
    | c >= 'a' && c <= 'z' = Letter c
    | c >= 'A' && c <= 'Z' = Letter c
    | c >= '0' && c <= '9' = Digit c
    | otherwise = OtherChar c

charToPunctuation :: Char -> Maybe Punctuation
charToPunctuation ',' = Just Comma
charToPunctuation '.' = Just Period
charToPunctuation '!' = Just Exclamation
charToPunctuation '?' = Just Question
charToPunctuation ':' = Just Colon
charToPunctuation ';' = Just Semicolon
charToPunctuation '-' = Just Dash
charToPunctuation '"' = Just Quotation
charToPunctuation '\'' = Just Quotation
charToPunctuation c | c `elem` ("()[]{}" :: [Char]) = Just (OtherPunct c)
charToPunctuation _ = Nothing

-- Extract text from TextWord
wordToText :: TextWord -> Text
wordToText (TextWord t) = t

-- Check if character is whitespace
isWhitespace :: Char -> Bool
isWhitespace c = c == ' ' || c == '\t' || c == '\n' || c == '\r'

-- Normalize whitespace: replace tabs and multiple spaces with single space
normalizeWhitespace :: Text -> Text
normalizeWhitespace = T.unwords . filter (not . T.null) . T.split isWhitespace
  where
    isWhitespace :: Char -> Bool
    isWhitespace c = c == ' ' || c == '\t' || c == '\n' || c == '\r'

