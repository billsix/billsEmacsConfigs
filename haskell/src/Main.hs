-- Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
-- Haskell port of the C texExpToPng CLI.
module Main (main) where

import Options.Applicative
import System.Exit (ExitCode (..), exitFailure)
import System.IO (hPutStrLn, stderr)
import System.Process (rawSystem)

data Options = Options
  { optExp :: Maybe String,
    optFile :: Maybe String,
    optSize :: Int,
    optOutput :: String,
    optBg :: Maybe String,
    optFg :: Maybe String
  }

optionsParser :: Parser Options
optionsParser =
  Options
    <$> optional (strOption (short 'e' <> long "exp" <> help "LaTeX expression to render"))
    <*> optional (strOption (short 'f' <> long "file" <> help "File containing the LaTeX expression"))
    <*> option auto (short 's' <> long "size" <> help "DPI size for output")
    <*> strOption (short 'o' <> long "output" <> help "Output PNG filename")
    <*> optional (strOption (short 'b' <> long "bg" <> help "dvipng background color"))
    <*> optional (strOption (short 'g' <> long "fg" <> help "dvipng foreground color"))

template :: String -> String
template e =
  "\\documentclass{standalone}\n"
    ++ "\\usepackage{amsmath}\n"
    ++ "\\begin{document}\n"
    ++ e
    ++ "\n\\end{document}\n"

-- Run cmd; on non-zero exit print "<cmd> command failed" and abort.
run :: String -> [String] -> IO ()
run cmd args = do
  code <- rawSystem cmd args
  case code of
    ExitSuccess -> return ()
    ExitFailure _ -> hPutStrLn stderr (cmd ++ " command failed") >> exitFailure

main :: IO ()
main = do
  opts <- execParser parserInfo
  expression <- case (optExp opts, optFile opts) of
    (Just e, _) -> return e
    (Nothing, Just f) -> readFile f
    (Nothing, Nothing) ->
      hPutStrLn stderr "one of --exp/-e or --file/-f is required" >> exitFailure
  writeFile "formula.tex" (template expression)
  run "latex" ["formula.tex"]
  let dvipngArgs =
        ["-D", show (optSize opts), "-T", "tight"]
          ++ maybe [] (\b -> ["-bg", b]) (optBg opts)
          ++ maybe [] (\f -> ["-fg", f]) (optFg opts)
          ++ ["-o", optOutput opts, "formula.dvi"]
  run "dvipng" dvipngArgs
  putStrLn ("PNG successfully created at " ++ optOutput opts)
  where
    parserInfo =
      info
        (optionsParser <**> helper)
        (progDesc "Render a LaTeX/TeX math expression to a PNG.")
