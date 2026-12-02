-- | Golden test for Day 2.
--
-- Embeds the puzzle's sample programs and asserts the part answers from the
-- statement (plus the golden sample). Exits non-zero on the first failure so
-- `cabal test` reports it.
module Main (main) where

import Day02 (parse, part1, part2, solve)
import System.Exit (exitFailure)

-- | A check on a known program/expected-pair, plus the full solve.
data Case = Case
  { prog :: String,
    wantP1 :: Int,
    wantP2 :: Int
  }

-- | The whole-program golden sample: `solve` on this program must produce the
-- expected pair. Kept apart from the rest so it is not derived via a partial
-- `head` on the sample list.
golden :: Case
golden = Case "obbvb" 16 25 -- part1 given as 16, part2 from the greedy rule

-- | The remaining samples, whose stated answers are checked individually.
others :: [Case]
others =
  [ Case "roygbv" 11 0, -- part1 given as 11 (part2 not supplied)
    Case "vbgyor" 30 0, -- part1 given as 30
    Case "vvvvvv" 35 0, -- part1 given as 35
    Case "rybryb" 16 32, -- part2 given as 32, rearranged rrbbyy
    Case "vrvbvg" 0 33, -- part2 given as 33, rearranged rvvvbg
    Case "groovyyoyo" 0 55, -- part2 given as 55
    Case "roygbvroygbvroygbv" 0 103 -- part2 given as 103
  ]

main :: IO ()
main = do
  let cases = others -- check each sample's stated answers
  failures <- fmap concat (mapM checkPart cases)
  let (a, b) = solve (prog golden)
      goldenFail =
        if a == wantP1 golden && b == wantP2 golden
          then []
          else ["solve " ++ show (prog golden) ++ " = " ++ show (a, b) ++ ", expected " ++ show (wantP1 golden, wantP2 golden)]
      allFailures = failures ++ goldenFail
  if null allFailures
    then putStrLn ("OK day2: golden=" ++ show (prog golden) ++ " samples checked=" ++ show (length cases))
    else do
      mapM_ putStrLn allFailures
      exitFailure

-- | Check the part of a sample that the statement supplies (the other is 0).
checkPart :: Case -> IO [String]
checkPart c =
  pure $
    case parse (prog c) of
      Left err -> ["failed to parse " ++ progName ++ ": " ++ err]
      Right colors ->
        concat
          [ check "part1" (wantP1 c) (part1 colors),
            check "part2" (wantP2 c) (part2 colors)
          ]
  where
    progName = prog c
    check _ 0 _ = [] -- sample does not state this part
    check part want got
      | want == got = []
      | otherwise =
          [ part ++ " " ++ progName ++ ": expected " ++ show want ++ ", got " ++ show got ]