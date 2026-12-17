// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
//
// Error strategy: `Run` throws `ToolFailedException`; `Execute` reports it and maps it
// to exit status 1.
using System.Diagnostics;
using System.Globalization;
using CommandLine;

internal static class Program
{
    private const string Template = """
        \documentclass{standalone}
        \usepackage{amsmath}
        \begin{document}
        %EXPR%
        \end{document}

        """;

    private static int Main(string[] args) =>
        Parser.Default.ParseArguments<Options>(args).MapResult(Execute, _ => 1);

    private static int Execute(Options options)
    {
        if (string.IsNullOrEmpty(options.Exp) && string.IsNullOrEmpty(options.File))
        {
            Console.Error.WriteLine("one of --exp/-e or --file/-f is required");
            return 1;
        }
        // The expression: the contents of --file when given, else the --exp text.
        string expression = string.IsNullOrEmpty(options.File)
            ? options.Exp ?? ""
            : File.ReadAllText(options.File);
        File.WriteAllText(
            "formula.tex",
            Template.Replace("%EXPR%", expression, StringComparison.Ordinal));

        try
        {
            Run("latex", ["formula.tex"]);
            Run("dvipng", DvipngArguments(options));
        }
        catch (ToolFailedException failure)
        {
            Console.Error.WriteLine(failure.Message);
            return 1;
        }

        Console.WriteLine($"PNG successfully created at {options.Output}");
        return 0;

        static string[] DvipngArguments(Options options) =>
        [
            "-D",
            options.Size.ToString(CultureInfo.InvariantCulture),
            "-T",
            "tight",
            .. string.IsNullOrEmpty(options.Bg) ? Array.Empty<string>() : ["-bg", options.Bg],
            .. string.IsNullOrEmpty(options.Fg) ? Array.Empty<string>() : ["-fg", options.Fg],
            "-o",
            options.Output,
            "formula.dvi",
        ];

        // Runs `file` with `arguments` and waits for it; stderr is inherited. Throws
        // ToolFailedException when it exits with a non-zero status.
        static void Run(string file, string[] arguments)
        {
            ProcessStartInfo startInfo = new(file, arguments);
            // Start returns null only when UseShellExecute reuses a process; it is false.
            using Process process = Process.Start(startInfo)!;
            process.WaitForExit();
            if (process.ExitCode != 0)
            {
                throw new ToolFailedException($"{file} command failed");
            }
        }
    }
}

/// <summary>A tool the program shells out to exited with a non-zero status.</summary>
internal sealed class ToolFailedException(string message) : Exception(message);

/// <summary>The command-line options; CommandLineParser fills them by reflection.</summary>
internal sealed class Options
{
    [Option('e', "exp", HelpText = "LaTeX expression to render")]
    public string? Exp { get; set; }

    [Option('f', "file", HelpText = "File containing the LaTeX expression")]
    public string? File { get; set; }

    [Option('s', "size", Required = true, HelpText = "DPI size for output")]
    public int Size { get; set; }

    [Option('o', "output", Required = true, HelpText = "Output PNG filename")]
    public string Output { get; set; } = "";

    [Option('b', "bg", HelpText = "dvipng background color")]
    public string? Bg { get; set; }

    [Option('g', "fg", HelpText = "dvipng foreground color")]
    public string? Fg { get; set; }
}
