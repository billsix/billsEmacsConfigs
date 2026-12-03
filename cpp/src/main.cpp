// Render a LaTeX/TeX math expression to a PNG via `latex` + `dvipng`.
// C++ port of the C texExpToPng CLI.

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

#include <getopt.h>
#include <sys/wait.h>
#include <unistd.h>

namespace {

// Run args[0] with args; stderr is inherited so the tool's messages show.
// Exits the process with status 1 on failure (mirrors the C original).
void run(const std::vector<std::string>& args) {
  std::vector<char*> argv;
  argv.reserve(args.size() + 1);
  for (const auto& a : args) argv.push_back(const_cast<char*>(a.c_str()));
  argv.push_back(nullptr);

  pid_t pid = fork();
  if (pid == 0) {
    execvp(argv[0], argv.data());
    std::perror(argv[0]);
    _exit(127);
  }
  int status = 0;
  waitpid(pid, &status, 0);
  if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
    std::cerr << args[0] << " command failed\n";
    std::exit(1);
  }
}

std::string read_file(const std::string& path) {
  std::ifstream in(path);
  if (!in) {
    std::cerr << "Error reading file '" << path << "'\n";
    std::exit(1);
  }
  return std::string(std::istreambuf_iterator<char>(in), {});
}

}  // namespace

int main(int argc, char** argv) {
  std::string expression, file, output, bg, fg;
  int size = 0;

  static const option longopts[] = {
      {"exp", required_argument, nullptr, 'e'},
      {"file", required_argument, nullptr, 'f'},
      {"size", required_argument, nullptr, 's'},
      {"output", required_argument, nullptr, 'o'},
      {"bg", required_argument, nullptr, 'b'},
      {"fg", required_argument, nullptr, 'g'},
      {nullptr, 0, nullptr, 0},
  };

  int c;
  while ((c = getopt_long(argc, argv, "e:f:s:o:b:g:", longopts, nullptr)) !=
         -1) {
    switch (c) {
      case 'e':
        expression = optarg;
        break;
      case 'f':
        file = optarg;
        break;
      case 's':
        size = std::atoi(optarg);
        break;
      case 'o':
        output = optarg;
        break;
      case 'b':
        bg = optarg;
        break;
      case 'g':
        fg = optarg;
        break;
      default:
        return 1;
    }
  }

  if (expression.empty() && file.empty()) {
    std::cerr << "one of --exp/-e or --file/-f is required\n";
    return 1;
  }
  if (size == 0 || output.empty()) {
    std::cerr << "--size and --output are required\n";
    return 1;
  }
  if (!file.empty()) expression = read_file(file);

  {
    std::ofstream tex("formula.tex");
    tex << "\\documentclass{standalone}\n"
        << "\\usepackage{amsmath}\n"
        << "\\begin{document}\n"
        << expression << "\n"
        << "\\end{document}\n";
  }

  run({"latex", "formula.tex"});

  std::vector<std::string> dvipng = {"dvipng",
                                     "-D",
                                     std::to_string(size),
                                     "-T",
                                     "tight"};
  if (!bg.empty()) {
    dvipng.push_back("-bg");
    dvipng.push_back(bg);
  }
  if (!fg.empty()) {
    dvipng.push_back("-fg");
    dvipng.push_back(fg);
  }
  dvipng.push_back("-o");
  dvipng.push_back(output);
  dvipng.push_back("formula.dvi");
  run(dvipng);

  std::cout << "PNG successfully created at " << output << "\n";
  return 0;
}
