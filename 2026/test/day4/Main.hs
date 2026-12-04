-- | Golden tests for Day 4.
--
-- The samples and the individual expected instruction counts come directly
-- from the puzzle statement. Part 1 reprints each line separately; part 2
-- joins all lines into one barcode before reprinting it.
module Main (main) where

import Day04 (solve)
import System.Exit (exitFailure)

sampleBarcodes :: [(String, Int)]
sampleBarcodes =
  [ ("rgbrgbrgbr", 3),
    ("?rv", 2),
    ("o??v???y", 5),
    ("??bg?v??", 4),
    ("??b?????", 1),
    ("???", 1)
  ]

sample :: String
sample = unlines (map fst sampleBarcodes)

partTwoDocument :: String
partTwoDocument =
  unlines
    [ "rro??",
      "?g",
      "?g???",
      "??r?????",
      "??g?",
      "??",
      "yy?v?o",
      "???v",
      "b?g??",
      "?y??v?or",
      "????r?o",
      "??",
      "?????",
      "?r??v?r"
    ]

check :: String -> (Int, Int) -> (Int, Int) -> [String]
check label expected got
  | expected == got = []
  | otherwise = [label ++ ": expected " ++ show expected ++ ", got " ++ show got]

main :: IO ()
main = do
  let failures =
        concat
          [ check barcode (cost, cost) (solve (barcode ++ "\n"))
            | (barcode, cost) <- sampleBarcodes
          ]
          ++ check "part 1 sample total" (16, 29) (solve sample)
          ++ check "part 2 sample" (31, 16) (solve partTwoDocument)
  if null failures
    then putStrLn ("OK day4: " ++ show (length sampleBarcodes + 2) ++ " samples")
    else do
      mapM_ putStrLn failures
      exitFailure
