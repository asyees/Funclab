module Gaussian
  ( Matrix
  , solveSystem
  ) where

import Control.Parallel.Strategies (parList, rdeepseq, using)
import Data.List (foldl', maximumBy)
import Data.Ord (comparing)

type Matrix = [[Double]]

solveSystem :: Matrix -> Either String [Double]
solveSystem mat = do
  validated <- validateMatrix mat
  upper <- forwardEliminate validated
  backSubstitute upper

validateMatrix :: Matrix -> Either String Matrix
validateMatrix m
  | null m = Left "Matrix is empty."
  | any null m = Left "Matrix has an empty row."
  | not (allEqual (map length m)) = Left "Matrix rows must have the same length."
  | cols <= rows = Left "Augmented matrix must have more columns than rows."
  | otherwise = Right m
  where
    rows = length m
    cols = length (head m)
    allEqual (x:xs) = all (== x) xs
    allEqual [] = True

forwardEliminate :: Matrix -> Either String Matrix
forwardEliminate m = go 0 m
  where
    n = length m
    go k mat
      | k >= n = Right mat
      | otherwise = do
          (pivoted, pivotVal) <- pickAndSwap k mat
          if abs pivotVal < 1e-12
            then Left "Matrix is singular or ill-conditioned."
            else do
              let (above, rowK:below) = splitAt k pivoted
                  normPivotRow = map (/ pivotVal) rowK
                  eliminateRow row =
                    let factor = row !! k
                        scaledPivot = map (* factor) normPivotRow
                    in zipWith (-) row scaledPivot
                  newBelow = (map eliminateRow below) `using` parList rdeepseq
              go (k + 1) (above ++ normPivotRow : newBelow)

pickAndSwap :: Int -> Matrix -> Either String (Matrix, Double)
pickAndSwap k mat
  | k >= length mat = Left "Pivot index out of bounds."
  | otherwise =
      let (above, rest) = splitAt k mat
          indexed = zip [k..] rest
          (pivotIdx, pivotRow) = maximumBy (comparing (abs . (!! k) . snd)) indexed
          pivotVal = pivotRow !! k
          dropIdx i xs = take i xs ++ drop (i + 1) xs
          restWithoutPivot = dropIdx (pivotIdx - k) rest
      in Right (above ++ pivotRow : restWithoutPivot, pivotVal)

backSubstitute :: Matrix -> Either String [Double]
backSubstitute m = reverse <$> foldl' step (Right []) (zip [0..] (reverse m))
  where
    cols = length (head m)
    numVars = cols - 1
    step acc (i, row) = do
      xs <- acc
      let pivotCol = numVars - 1 - i  -- pivot column index (from bottom)
          coeff = row !! pivotCol
          known = zipWith (*) (drop (pivotCol + 1) row) (reverse xs)
          rhs = last row - sum known
      if abs coeff < 1e-12
        then Left "Zero on diagonal during back substitution."
        else Right (rhs / coeff : xs)

