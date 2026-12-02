-- | Advent of Code 2026, Day 2.
--
-- The robot follows instructions, each naming a waypoint color. Waypoints
-- repeat in the cycle @roygbv@. A move from the current position to the next
-- waypoint of the indicated color costs the distance along the cycle (1..6).
--
-- Part 1: total distance for the program in the given order.
-- Part 2: reorder the instructions greedily so every move is the furthest
-- possible given the remaining counts, and report that total distance.
module Day02
  ( parse,
    part1,
    part2,
    solve,
  )
where

import Data.Char (isSpace)
import Data.List (maximumBy)
import Data.Map.Strict (Map)
import Data.Ord (comparing)
import qualified Data.Map.Strict as Map

-- | A color's position in the repeated @roygbv@ cycle (red = 0 ... violet = 5).
newtype Color = Color Int
  deriving (Eq, Ord, Show)

-- | Map from a program letter to its position in the cycle.
-- @r o y g b v@ correspond to positions @0 1 2 3 4 5@.
colorTable :: [(Char, Color)]
colorTable = zip "roygbv" [Color 0, Color 1, Color 2, Color 3, Color 4, Color 5]

-- | Parse a program into a list of colors. Whitespace is ignored so a
-- multi-line or wrapped input still works; any other character is an error.
parse :: String -> Either String [Color]
parse = traverse parseChar . filter (not . isSpace)
  where
    parseChar :: Char -> Either String Color
    parseChar c =
      case lookup c colorTable of
        Just color -> Right color
        Nothing -> Left ("expected one of \"roygbv\", got: " ++ show c)

-- | Distance along the cycle from the current position to the target color.
-- A move of 0 in-mod-6 means a full lap, i.e. distance 6.
move :: Color -> Color -> Int
move (Color current) (Color target) =
  let d = (target - current) `mod` 6
   in if d == 0 then 6 else d

-- | Total distance travelled when obeying the instructions in order,
-- starting at the red waypoint.
part1 :: [Color] -> Int
part1 = snd . foldl' step (Color 0, 0)
  where
    step :: (Color, Int) -> Color -> (Color, Int)
    step (pos, total) target = (target, total + move pos target)

-- | Greedy total distance: at every step pick the instruction that moves the
-- robot the furthest given the colors still available.
part2 :: [Color] -> Int
part2 colors = go counts (Color 0) n
  where
    n :: Int
    n = length colors
    counts :: Map Int Int
    counts = Map.fromListWith (+) [(c, 1) | Color c <- colors]
    go :: Map Int Int -> Color -> Int -> Int
    go _ _ 0 = 0
    go m pos remaining =
      let best = pickBest m pos
       in move pos best + go (decrement best m) best (remaining - 1)
    -- The available color that is furthest from the current position.
    pickBest :: Map Int Int -> Color -> Color
    pickBest m (Color pos) =
      maximumBy
        (comparing (\(Color c) -> move (Color pos) (Color c)))
        [Color c | c <- Map.keys m]
    -- Remove one instance of a color, dropping the key once it is exhausted.
    decrement :: Color -> Map Int Int -> Map Int Int
    decrement (Color c) m =
      case Map.lookup c m of
        Just 1 -> Map.delete c m
        Just cnt -> Map.insert c (cnt - 1) m
        Nothing -> m -- unreachable: we only decrement available colors

-- | Run both parts over the raw puzzle text.
solve :: String -> (Int, Int)
solve raw =
  case parse raw of
    Left err -> error err
    Right colors -> (part1 colors, part2 colors)