-- | Golden tests for Day 3.
--
-- Each sample comes from the puzzle statement. A 'Nothing' expectation means
-- the statement did not give an answer for that part of that particular map.
module Main (main) where

import Day03 (parse, part1, part2, solve)
import System.Exit (exitFailure)

data Case = Case
  { label :: String,
    grid :: String,
    expected1 :: Maybe Int,
    expected2 :: Maybe Int
  }

-- | Map whose answers for both parts appear in the statement.
bothPartsGrid :: String
bothPartsGrid =
  unlines
    [ "#.###",
      ".##.#",
      "##.##",
      ".#.#.",
      ".##.#"
    ]

samples :: [Case]
samples =
  [ Case "axis-single-a" (unlines ["#...#", ".....", ".....", ".....", "#...#"]) (Just 1) (Just 1),
    Case "axis-single-b" (unlines [".#..#", ".....", ".....", ".#..#", "....."]) (Just 1) Nothing,
    Case "axis-single-c" (unlines [".....", ".....", ".##..", ".##..", "....."]) (Just 1) Nothing,
    Case "axis-solid-five" (unlines (replicate 5 "#####")) (Just 30) Nothing,
    Case "axis-two-a" (unlines ["#..#", ".##.", ".##.", "#..#"]) (Just 2) Nothing,
    Case "axis-two-b" (unlines ["#...#", ".....", "..#.#", ".....", "#.#.#"]) (Just 2) Nothing,
    Case "axis-two-c" (unlines ["#...#..", ".......", "..#...#", ".......", "#...#..", ".......", "..#...#"]) (Just 2) Nothing,
    Case "axis-two-d" (unlines [".##..", ".##.#", ".....", "#.##.", "..##."]) (Just 2) Nothing,
    Case "axis-five" (unlines ["#.#.#", ".....", "#.#.#", ".....", "#.#.#"]) (Just 5) Nothing,
    Case "rotated-single-a" (unlines [".#...", "....#", ".....", "#....", "...#."]) Nothing (Just 1),
    Case "rotated-single-b" (unlines ["..#..", ".....", "#...#", ".....", "..#.."]) Nothing (Just 1),
    Case "rotated-single-c" (unlines ["....#..", ".......", "#......", ".......", "......#", ".......", "..#...."]) Nothing (Just 1),
    Case "rotated-six-a" (unlines ["#..#..#", ".......", ".......", "#..#..#", ".......", ".......", "#..#..#"]) Nothing (Just 6),
    Case "rotated-six-b" (unlines ["..#....", "....#..", ".#....#", "...#...", "#....#.", "..#....", "....#.."]) Nothing (Just 6),
    Case "rotated-solid-seven" (unlines (replicate 7 "#######")) Nothing (Just 196),
    Case "both-parts" bothPartsGrid (Just 1) (Just 5)
  ]

checkCase :: Case -> [String]
checkCase c =
  case parse (grid c) of
    Left err -> [label c ++ ": parse failed: " ++ err]
    Right trees ->
      concat
        [ check (label c) "part1" (expected1 c) (part1 trees),
          check (label c) "part2" (expected2 c) (part2 trees)
        ]

check :: String -> String -> Maybe Int -> Int -> [String]
check _ _ Nothing _ = []
check name part (Just want) got
  | want == got = []
  | otherwise = [name ++ " " ++ part ++ ": expected " ++ show want ++ ", got " ++ show got]

checkSolve :: [String]
checkSolve =
  let got = solve bothPartsGrid
      want = (1, 5)
   in if got == want
        then []
        else ["solve: expected " ++ show want ++ ", got " ++ show got]

main :: IO ()
main = do
  let failures = concatMap checkCase samples ++ checkSolve
  if null failures
    then putStrLn ("OK day3: " ++ show (length samples) ++ " samples")
    else do
      mapM_ putStrLn failures
      exitFailure
