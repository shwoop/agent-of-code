-- | Advent of Code 2026, Day 1.
--
-- Part 1: multiply together the three IDs that appear most often.
-- Part 2: multiply together the three IDs that appear least often.
module Day01
  ( parse,
    part1,
    part2,
    solve,
  )
where

import Data.List (sortOn)
import Data.Ord (Down (Down))
import qualified Data.Map.Strict as Map

-- | The list of IDs, in input order.
newtype Input = Input [Int]

-- | Parse the puzzle text into a typed model. Total: never partial.
parse :: String -> Either String Input
parse = fmap Input . traverse parseId . words
  where
    parseId :: String -> Either String Int
    parseId w =
      case reads w of
        [(n, "")] -> Right n
        _ -> Left ("expected an integer, got: " ++ w)

-- | Frequency of each ID. Map keys are individual IDs.
counts :: Input -> Map.Map Int Int
counts (Input ids) = Map.fromListWith (+) [(i, 1 :: Int) | i <- ids]

-- | Multiply together the three IDs that appear most often.
part1 :: Input -> Int
part1 = product . map fst . take 3 . sortOn (Down . snd) . Map.toList . counts

-- | Multiply together the three IDs that appear least often.
part2 :: Input -> Int
part2 = product . map fst . take 3 . sortOn (Down . Down . snd) . Map.toList . counts

-- | Run both parts over the raw puzzle text.
solve :: String -> (Int, Int)
solve raw =
  case parse raw of
    Left err -> error err
    Right input -> (part1 input, part2 input)