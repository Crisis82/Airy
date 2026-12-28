%% presenta.cls - Airy class for slides, based on `beamer'.
%% Copyright 2026 Filippo Merlo. https://github.com/Crisis82/airy
%% Released under the LaTeX Project Public License 1.3c.
%% Early inspiration: the Thud template, https://github.com/miculan/thud
%%
%% Options:
%%   banner={a,b}   banners on the title slide, side by side
%%   dark           light text on dark slides
%% Any other option goes to `beamer', e.g. handout or aspectratio=43
%% (the default is 16:9).
%%
%% Extras:
%%   \begin{frame}[right]{Title}   title on the right, for this frame only
%%   \standout{Text}               a slide with one big sentence
%%   \references                   bibliography slide, only if something is cited
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesClass{presenta}[2026/12/28 v0.9.0 Airy class for slides]

\def\presenta@banners{}
\DeclareKeys{
  banner.store = \presenta@banners,
  dark.code    = \PassOptionsToPackage{dark}{airy},
  unknown.code = \PassOptionsToClass{\CurrentOption}{beamer},
}
\PassOptionsToClass{aspectratio=169}{beamer}   % before the options, which may replace it
\ProcessKeyOptions

\LoadClass{beamer}

\usefonttheme{professionalfonts}   % keep Piuma Math instead of beamer's maths
\RequirePackage{ragged2e}          % \justifying inside columns
\RequirePackage{varwidth}          % boxes as wide as their text, up to a limit

% `note' is both the Airy box \begin{note}...\end{note} and beamer's speaker
% note \note{...}. The box would replace beamer's command, because an
% environment named `note' is a command \note: so beamer's command is saved
% here and \note picks one of the two below.
\let\presenta@speakernote\note
\RequirePackage{airy}
\RequirePackage{airy-shorthands}
\usetikzlibrary{overlay-beamer-styles}   % beamer overlays inside TikZ pictures
\let\presenta@notebox\note
\def\presenta@notename{note}
\def\note{%
  \ifx\@currenvir\presenta@notename
    \expandafter\presenta@notebox
  \else
    \expandafter\presenta@speakernote
  \fi}

%=============================================================================
% Look
%=============================================================================
% Small text in accentmedium, which keeps its contrast on the page; accent is
% for large titles and shapes.
\setbeamercolor{normal text}{fg=airyfg, bg=airybg}
\setbeamercolor{structure}{fg=accentmedium}
\setbeamercolor{item}{fg=accentmedium}
\setbeamercolor{caption name}{fg=accentmedium}
\setbeamercolor{bibliography entry author}{fg=airyfg}
\setbeamercolor{bibliography entry location}{fg=graydark}
\setbeamercolor{bibliography entry note}{fg=graydark}
\setbeamerfont{caption name}{series=\bfseries}
\setbeamerfont{enumerate item}{series=\bfseries}
\setbeamertemplate{itemize item}{$\bullet$}
\setbeamertemplate{itemize subitem}{$\circ$}
\setbeamertemplate{navigation symbols}{}
\setbeamertemplate{headline}{}
\setbeamertemplate{frametitle continuation}{}

% a thin accent frame around every slide
\setbeamertemplate{background}{%
  \begin{tikzpicture}
    \useasboundingbox (0,0) rectangle (\paperwidth,\paperheight);
    \fill[accentlight] (0,0) rectangle (\paperwidth,\paperheight);
    \fill[airybg, rounded corners=0.4cm] (7pt,6pt) rectangle (\paperwidth-7pt,\paperheight-6pt);
  \end{tikzpicture}}

% slide number at the bottom right
\setbeamertemplate{footline}{%
  \begin{tikzpicture}[remember picture, overlay]
    \node[anchor=south east] at ([xshift=-14pt,yshift=6pt]current page.south east)
      {\textcolor{graydark}{\insertframenumber/\inserttotalframenumber}};
  \end{tikzpicture}}

% A slide without number, not counted: title, contents, section slides.
\NewDocumentEnvironment{presenta@plainframe}{O{} +b}
  {\setbeamertemplate{footline}{}%
   \begin{frame}[noframenumbering,#1]#2\end{frame}}
  {}

%=============================================================================
% Title slide
%=============================================================================
\newcommand\presenta@bannerrow{%
  \ifx\presenta@banners\@empty
    \vskip 1.2cm
  \else
    % the banners share 80% of the width
    \@tempcnta=0
    \@for\presenta@banner:=\presenta@banners\do{\advance\@tempcnta by 1}%
    \@tempdima=\dimexpr 0.8\textwidth/\@tempcnta\relax
    \begin{columns}[c]
      \@for\presenta@banner:=\presenta@banners\do{%
        \begin{column}{\@tempdima}
          \centering\airybanner[width=\linewidth]{\presenta@banner}
        \end{column}}%
    \end{columns}%
  \fi}

\renewcommand\airyfieldlabel[1]{\textcolor{accentmedium}{\textsc{#1}}}
\setlength\airyfieldskip{0.1cm}

\defbeamertemplate*{title page}{airy}{%
  \presenta@bannerrow
  \vfill
  {\raggedright\leftskip=8pt
    \ifx\airy@overtitle\@empty\else
      {\footnotesize\textsc{\airy@overtitle}\par}%
    \fi
    {\LARGE\bfseries\textcolor{accent}{\inserttitle}\par}%
    \ifx\insertsubtitle\@empty\else
      {\large\textcolor{accent}{\textsi{\insertsubtitle}}\par}%
    \fi}%
  \vskip 0.7cm
  \small
  \begin{columns}[T]
    \begin{column}{0.4\textwidth}
      \raggedright
      \airypeople{\authorname}{\authorsname}{\beamer@andstripped}
    \end{column}
    \hfill
    \begin{column}{0.4\textwidth}
      \raggedleft
      \airysupervisors
    \end{column}
  \end{columns}
  \begin{center}\insertdate\end{center}}

% \maketitle outside a frame gives an uncounted title slide
\renewcommand\maketitle{\begin{presenta@plainframe}\titlepage\end{presenta@plainframe}}

%=============================================================================
% Section slides, contents, standout
%=============================================================================
% Every \section opens with a slide that shows its title.
\AtBeginSection[]{%
  \begin{presenta@plainframe}
    \centering
    \vspace{1cm}
    \tikz\node[fill=accent, text=white, rounded corners, inner xsep=60pt,
        minimum height=1.2cm, font=\huge\scshape\bfseries]
      {\begin{varwidth}{0.55\paperwidth}\centering\insertsectionhead\end{varwidth}};
  \end{presenta@plainframe}}

\setbeamertemplate{section in toc}{%
  {\Large\textcolor{accent}{\textbf{\inserttocsectionnumber}}}%
  \hskip 1.5ex
  {\Large\bfseries\textcolor{airyfg}{\inserttocsection}}}

% \tableofcontents outside a frame makes its own slide; inside a frame it is
% beamer's, e.g. \tableofcontents[currentsection].
\let\presenta@tableofcontents\tableofcontents
\renewcommand\tableofcontents[1][]{%
  \ifbeamer@inframe
    \presenta@tableofcontents[#1]%
  \else
    \begin{presenta@plainframe}[allowframebreaks,toc]{\textsc{\contentsname}}
      \presenta@tableofcontents[#1]
    \end{presenta@plainframe}%
  \fi}

\newcommand\standout[1]{%
  \begin{presenta@plainframe}
    \centering\vspace{1cm}
    {\color{accent}\Large\bfseries #1}
  \end{presenta@plainframe}}

%=============================================================================
% Frame titles: on the left (default), on the right, and the big one of the
% contents slide. The title is a pill that touches the frame of the slide; a
% subtitle sits in an outlined box that starts under the end of the pill.
%=============================================================================
\pgfdeclarelayer{presenta@back}
\pgfsetlayers{presenta@back,main}
\tikzset{
  presenta title/.style    = {fill=accent, text=white, rounded rectangle,
                              minimum height=0.6cm, inner xsep=15pt},
  presenta subtitle/.style = {text=accentmedium, minimum height=0.6cm, inner xsep=10pt,
                              font=\large\mdseries\airysemibold\itshape},
}

% \presenta@titlebar{<side>}{<step in from the paper edge>}{<font>}
% side: west (left) or east (right), the side of the slide the title touches
\newcommand\presenta@titlebar[3]{%
  \begin{beamercolorbox}[wd=\paperwidth,ht=1.2cm]{frametitle}
    \begin{tikzpicture}[remember picture, overlay]
      % a long title breaks into lines, and the pill grows downwards
      \node[presenta title, rounded rectangle #1 arc=none, anchor=north #1, font=#3\bfseries]
        (title) at ([xshift=#2, yshift=-17pt]current page.north #1)
        {\begin{varwidth}{0.6\paperwidth}\insertframetitle\end{varwidth}};
      \ifx\insertframesubtitle\@empty\else
        % the subtitle starts at the end of the pill; its outline, drawn
        % behind, goes on under the pill
        \node[presenta subtitle, anchor=#1] (subtitle)
          at ($(title.center)!-1!(title.#1)$)
          {\begin{varwidth}{0.25\paperwidth}\insertframesubtitle\end{varwidth}};
        \begin{pgfonlayer}{presenta@back}
          \draw[accent, rounded corners]
            ($(subtitle.center)!-1!(subtitle.south #1)$) rectangle (title.center |- subtitle.south);
        \end{pgfonlayer}
      \fi
    \end{tikzpicture}%
  \end{beamercolorbox}}

\defbeamertemplate*{frametitle}{left}{\presenta@titlebar{west}{7pt}{\Large}}
\defbeamertemplate{frametitle}{right}{\presenta@titlebar{east}{-7pt}{\Large}}
\defbeamertemplate{frametitle}{toc}{\presenta@titlebar{east}{-7pt}{\huge}}

% The frame options [right] and [toc] change the title of their frame only:
% every frame starts again from the left.
\define@key{beamerframe}{right}[true]{\setbeamertemplate{frametitle}[right]}
\define@key{beamerframe}{toc}[true]{\setbeamertemplate{frametitle}[toc]}
\BeforeBeginEnvironment{frame}{\setbeamertemplate{frametitle}[left]}

%=============================================================================
% Bibliography slide, only when something was cited
%=============================================================================
\newif\ifpresenta@cited
\AtEveryCitekey{\global\presenta@citedtrue}
\AddToHook{cmd/nocite/before}{\global\presenta@citedtrue}
\newcommand\references{%
  \ifpresenta@cited
    \begin{presenta@plainframe}[allowframebreaks,right]{\textsc{\refname}}
      \printbibliography[heading=none]
    \end{presenta@plainframe}%
  \fi}

\endinput
