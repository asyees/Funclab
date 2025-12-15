module Main where

import TextProcessor.Processing
import System.Environment (getArgs)
import System.Exit (exitFailure)
import qualified Data.Text as T
import qualified Data.Text.IO as TIO

main :: IO ()
main = do
    args <- getArgs
    case args of
        [filePath, letterStr] | length letterStr == 1 -> do
            let letter = head letterStr
            content <- TIO.readFile filePath
            let sortedWords = processTextFile letter content
            let output = formatSortedWords letter sortedWords
            TIO.putStrLn $ T.pack "=== Words sorted by count of letter '" 
                        <> T.singleton letter 
                        <> T.pack "' (ascending), then alphabetically ===\n"
            TIO.putStrLn output
        [_filePath, _letterStr] -> do
            putStrLn "Error: Letter must be a single character."
            putStrLn "Usage: text-processor <file> <letter>"
            exitFailure
        _ -> do
            putStrLn "Usage: text-processor <file> <letter>"
            putStrLn ""
            putStrLn "Example: text-processor textbook.txt a"
            putStrLn ""
            putStrLn "This program:"
            putStrLn "  1. Reads a text file"
            putStrLn "  2. Normalizes whitespace (replaces tabs and multiple spaces with single space)"
            putStrLn "  3. Extracts all words"
            putStrLn "  4. Sorts words by increasing count of the specified letter"
            putStrLn "  5. Words with equal counts are sorted alphabetically"
            exitFailure

