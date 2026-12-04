-- | Thin executable for Day 4.
--
-- Reads the puzzle input from a path given as the first argument (defaulting
-- to @input/day04.txt@) and prints both answers. All puzzle logic lives in the
-- Day04 module under test.
module Main (main) where

import Day04 (solve)
import System.Environment (getArgs)

defaultInput :: FilePath
defaultInput = "input/day04.txt"

main :: IO ()
main = do
  args <- getArgs
  let path = case args of
        (p : _) -> p
        [] -> defaultInput
  contents <- readFile path
  let (a, b) = solve contents
  putStrLn ("Part 1: " ++ show a ++ "\nPart 2: " ++ show b)
