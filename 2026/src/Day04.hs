-- | Advent of Code 2026, Day 4: Perilous Pier.
--
-- Each line is a barcode with unknown colors represented by @?@. The printer
-- takes a short instruction sequence and repeats it until the requested length
-- has been printed, so a sequence of length @p@ matches a barcode exactly when
-- every known color agrees at positions with the same remainder modulo @p@.
-- Part 1 reprints each line separately. Part 2 treats the whole document as a
-- single barcode after its newlines are removed.
module Day04
  ( parse,
    part1,
    part2,
    solve,
  )
where

import Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import Data.Set (Set)
import qualified Data.Set as Set

-- | A barcode: six known colors plus @?@ for an illegible position.
type Barcode = String

-- | The parsed puzzle input, one barcode per line.
newtype Barcodes = Barcodes [Barcode]

validColors :: String
validColors = "roygbv?"

-- | Parse the barcode list, rejecting empty lines and unknown characters.
-- Carriage returns are dropped so CRLF input is accepted too.
parse :: String -> Either String Barcodes
parse raw
  | null rows = Left "empty barcode list"
  | any null rows = Left "barcodes must be non-empty"
  | any (any (`notElem` validColors)) rows =
      Left "barcodes may contain only 'r', 'o', 'y', 'g', 'b', 'v', and '?'"
  | otherwise = Right (Barcodes rows)
  where
    rows = map (filter (/= '\r')) (lines raw)

-- | Sum the minimum number of printer instructions needed for each barcode.
part1 :: Barcodes -> Int
part1 (Barcodes barcodes) = sum (map minInstructions barcodes)

-- | Join the lines into the single giant barcode and find its shortest
-- instruction sequence.
part2 :: Barcodes -> Int
part2 (Barcodes barcodes) = minInstructions (concat barcodes)

-- | Run both parts over the raw puzzle text.
solve :: String -> (Int, Int)
solve raw =
  case parse raw of
    Left err -> error err
    Right barcodes -> (part1 barcodes, part2 barcodes)

-- | Find the shortest repeating instruction sequence that matches every known
-- color. The full barcode is always a valid fallback pattern.
minInstructions :: Barcode -> Int
minInstructions barcode = search 1
  where
    n :: Int
    n = length barcode

    search :: Int -> Int
    search period
      | period > n = n
      | consistent period = period
      | otherwise = search (period + 1)

    -- A period is valid when each remainder maps to at most one color. Wildcards
    -- add no constraint, so they are simply omitted.
    consistent :: Int -> Bool
    consistent period = all ((== 1) . Set.size) (Map.elems (constraints period))

    constraints :: Int -> Map Int (Set Char)
    constraints period =
      Map.fromListWith
        Set.union
        [ (index `mod` period, Set.singleton color)
          | (index, color) <- zip [0 ..] barcode,
            color /= '?'
        ]
