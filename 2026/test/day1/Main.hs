-- | Golden test for Day 1.
--
-- Embeds the puzzle's sample input and asserts both part answers. Exits
-- non-zero if either assertion fails, so `cabal test` reports a failure.
module Main (main) where

import Day01 (solve)
import System.Exit (exitFailure)

sample :: String
sample =
  unlines
    [ "57",
      "57",
      "55",
      "57",
      "76",
      "78",
      "57",
      "45",
      "43",
      "78",
      "43",
      "76",
      "43",
      "78",
      "57",
      "45",
      "57",
      "76",
      "43",
      "43",
      "76"
    ]

expectedPart1 :: Int
expectedPart1 = 186276

expectedPart2 :: Int
expectedPart2 = 193050

main :: IO ()
main = case solve sample of
  (a, b)
    | a == expectedPart1 && b == expectedPart2 ->
        putStrLn ("OK day1: part1=" ++ show a ++ " part2=" ++ show b)
    | otherwise -> do
        putStrLn
          ( "FAIL day1: expected "
              ++ show (expectedPart1, expectedPart2)
              ++ " got "
              ++ show (a, b)
          )
        exitFailure