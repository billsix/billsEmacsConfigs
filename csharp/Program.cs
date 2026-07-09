// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// C# port of the C texExpToPng CLI.
using System.Diagnostics;
using CommandLine;

internal class Program
{
    private const string Template =
        "\\documentclass{standalone}\n"
        + "\\usepackage{amsmath}\n"
        + "\\begin{document}\n"
        + "%EXPR%\n"
        + "\\end{document}\n";

    private static int Main(string[] args) =>
        Parser.Default.ParseArguments<Options>(args).MapResult(Execute, _ => 1);

    private static int Execute(Options o)
    {
        string? expr = o.Exp;
        if (string.IsNullOrEmpty(expr) && string.IsNullOrEmpty(o.File))
        {
            Console.Error.WriteLine("one of --exp/-e or --file/-f is required");
            return 1;
        }
        if (!string.IsNullOrEmpty(o.File))
        {
            expr = File.ReadAllText(o.File);
        }

        File.WriteAllText("formula.tex", Template.Replace("%EXPR%", expr));

        Run("latex", "formula.tex");

        var dvipng = new List<string> { "-D", o.Size.ToString(), "-T", "tight" };
        if (!string.IsNullOrEmpty(o.Bg))
        {
            dvipng.Add("-bg");
            dvipng.Add(o.Bg);
        }
        if (!string.IsNullOrEmpty(o.Fg))
        {
            dvipng.Add("-fg");
            dvipng.Add(o.Fg);
        }
        dvipng.AddRange(new[] { "-o", o.Output, "formula.dvi" });
        Run("dvipng", dvipng.ToArray());

        Console.WriteLine($"PNG successfully created at {o.Output}");
        return 0;
    }

    // Run file+args; stderr is inherited. Exits with status 1 on failure
    // (mirrors the C original).
    private static void Run(string file, params string[] args)
    {
        var psi = new ProcessStartInfo(file);
        foreach (var a in args)
        {
            psi.ArgumentList.Add(a);
        }
        using var p = Process.Start(psi)!;
        p.WaitForExit();
        if (p.ExitCode != 0)
        {
            Console.Error.WriteLine($"{file} command failed");
            Environment.Exit(1);
        }
    }
}

internal class Options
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
