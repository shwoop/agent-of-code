-- | Thin executable for Day 1.
--
-- Reads the puzzle input from a path given as the first argument (defaulting
-- to @input/day01.txt@) and prints the answer. All logic lives in the Day01
-- module under test.
module Main (main) where

import Day01 (solve)
import System.Environment (getArgs)

defaultInput :: FilePath
defaultInput = "input/day01.txt"

main :: IO ()
main = do
  args <- getArgs
  let path = case args of
        (p : _) -> p
        [] -> defaultInput
  contents <- readFile path
  case solve contents of
    (a, b) -> putStrLn ("Part 1: " ++ show a ++ "\nPart 2: " ++ show b)