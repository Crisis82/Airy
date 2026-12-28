%% academica.cls - Airy class for theses, notes and reports, based on `book'.
%% Copyright 2026 Filippo Merlo. https://github.com/Crisis82/airy
%% Released under the LaTeX Project Public License 1.3c.
%% Early inspiration: the Thud template, https://github.com/miculan/thud
%%
%% Options:
%%   banner={a,b}   banners at the top of the title page, in this order
%%   dark           light text on a dark page
%%   pdfa           PDF/A-2b, the format universities ask for to archive a thesis
%% Any other option goes to `book', e.g. oneside.
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesClass{academica}[2026/12/28 v0.9.0 Airy class for theses and notes]

\def\academica@banners{}
\newif\ifacademica@pdfa
\DeclareKeys{
  banner.store = \academica@banners,
  pdfa.if      = academica@pdfa,
  dark.code    = \PassOptionsToPackage{dark}{airy},
  unknown.code = \PassOptionsToClass{\CurrentOption}{book},
}
\ProcessKeyOptions
% pdfa is ours: hyperref would also read the global option and warn.
\@expandtwoargs\@removeelement{pdfa}{\@classoptionslist}\@classoptionslist

% PDF/A comes from LaTeX's \DocumentMetadata, which refuses to run once
% \documentclass has started. Before `book' is loaded it still works, so we
% hide \documentclass for a moment. A \DocumentMetadata in the document wins.
\ifacademica@pdfa
  \IfDocumentMetadataTF{}{%
    \let\academica@documentclass\documentclass
    \let\documentclass\relax
    \DocumentMetadata{pdfversion=1.7, pdfstandard=a-2b}% PDF/A-2b forbids PDF 2.0
    \makeatletter   % \DocumentMetadata ends with \makeatother
    \let\documentclass\academica@documentclass}
\fi

\LoadClass[a4paper,12pt]{book}
\PassOptionsToPackage{pdfusetitle}{hyperref}   % PDF title and author from \title and \author

\RequirePackage{geometry}
\RequirePackage[newparttoc]{titlesec}   % newparttoc: parts get a number in the contents
\RequirePackage{titletoc}
\RequirePackage{enumitem}
\RequirePackage{noindentafter}
\RequirePackage{airy}
\RequirePackage{airy-shorthands}
\RequirePackage[figure,table,lstlisting]{totalcount}   % must follow listings

%=============================================================================
% Page layout
%=============================================================================
\if@twoside
  \geometry{
    bindingoffset = .02\paperwidth,
    inner = .095\paperwidth, outer = .085\paperwidth,
    nofoot, nomarginpar,
    vdivide = {.085\paperheight,*,.075\paperheight},
  }
\else
  % single-sided documents use space between paragraphs instead of indents
  \geometry{hcentering, nofoot, nomarginpar, vdivide={.08\paperheight,*,.06\paperheight}}
  \setlength{\parindent}{0pt}
  \setlength{\parskip}{.5\baselineskip plus 2pt}
\fi

% Running head: CHAPTER --- Section: subsection
% The titles go in marks (\leftmark, \rightmark), which LaTeX reads from the
% page being printed, so the head never names a section of the next page.
\def\academica@section{}
\renewcommand\chaptermark[1]{\markboth{#1}{}}
\renewcommand\sectionmark[1]{\gdef\academica@section{#1}\markright{#1}}
\renewcommand\subsectionmark[1]{\markright{\academica@section:\ #1}}

\newcommand\academica@head{%
  {\footnotesize\color{accentdark}%
    \MakeUppercase{\leftmark}%
    \protected@edef\@tempa{\rightmark}%
    \ifx\@tempa\@empty\else\ \textemdash\ \textit{\rightmark}\fi}}

\def\ps@academica{%
  \def\@evenhead{\thepage\hfill\academica@head}%
  \def\@oddhead{\academica@head\hfill\thepage}%
  \let\@evenfoot\@empty
  \let\@oddfoot\@empty}
\let\ps@plain\ps@empty   % no page number on the first page of a chapter

% The blank page before a chapter has no head either.
\renewcommand\cleardoublepage{%
  \clearpage
  \if@twoside\ifodd\c@page\else\hbox{}\thispagestyle{empty}\newpage\fi\fi}

%=============================================================================
% Parts and chapters
%=============================================================================
% blue!160 goes past the colour itself: a darker blue
\titleformat{\part}[display]
  {\centering\Huge}
  {\bfseries\scshape\color{blue!160}\partname\ \ \thepart}
  {2em}
  {\airysemibold\itshape}

% A numbered chapter has its number big, on the right of the title. Chapters
% in the front and back matter and \chapter* have no number.
\newcommand\academica@numberedchapter[1]{%
  #1\hfill{\fontsize{100}{60}\selectfont\textcolor{accent}{\thechapter}}}
\titleformat{\chapter}[block]{\huge\bfseries}{}{0pt}{\academica@numberedchapter}
\titleformat{name=\chapter,numberless}[block]{\huge\bfseries}{}{0pt}{}

% The front matter has no head and no page numbers, so its entries in the
% contents have no page number either.
\pagestyle{academica}
\newif\ifacademica@tocpage \academica@tocpagetrue
\let\academica@frontmatter\frontmatter
\renewcommand\frontmatter{%
  \academica@frontmatter
  \pagestyle{empty}%
  \addtocontents{toc}{\protect\academica@tocpagefalse}}
\let\academica@mainmatter\mainmatter
\renewcommand\mainmatter{%
  \academica@mainmatter
  \pagestyle{academica}%
  \addtocontents{toc}{\protect\academica@tocpagetrue}}

%=============================================================================
% Front matter
%=============================================================================
\newcommand\acknowledgements{\chapter*{\textcolor{accentmedium}{\acknowledgementsname}}}
\providecommand\abstractname{Abstract}
% \abstract* keeps the abstract out of the contents
\NewDocumentCommand\abstract{s}{%
  \IfBooleanTF{#1}
    {\chapter*{\textcolor{accentmedium}{\abstractname}}}
    {\chapter[\abstractname]{\textcolor{accentmedium}{\abstractname}}}}
\newcommand\summary{\chapter[\summaryname]{\textcolor{accentmedium}{\summaryname}}}

% \keywords{a \and b \and c}
\newcommand\keywords[1]{%
  \par\bigskip
  \noindent\textbf{\keywordsname: }{\def\and{\unskip, }#1}%
  \par\smallskip}

\NewDocumentEnvironment{dedication}{}
  {\cleardoublepage\thispagestyle{empty}%
   \vspace*{0pt plus .3fil}%
   \begin{flushright}\itshape}
  {\end{flushright}%
   \vspace*{0pt plus .6fil}%
   \newpage\thispagestyle{empty}}

%=============================================================================
% Lists and floats
%=============================================================================
\setlist[itemize,2]{label=$\circ$}
\setlist[itemize,3]{label=--}
\NoIndentAfterEnv{figure}
\NoIndentAfterEnv{table}
\NoIndentAfterEnv{lstlisting}

%=============================================================================
% Title page
%=============================================================================
% Default date: the academic year of the graduation session. Sessions up to
% March belong to the previous academic year. \date{...} replaces it.
\def\@date{%
  \begingroup
    \count@=\year
    \ifnum\month>3 \advance\count@ -1 \else \advance\count@ -2 \fi
    \the\count@--\advance\count@ 1 \the\count@
  \endgroup}

\newcommand\academica@bannerlist{%
  \ifx\academica@banners\@empty
    \rule{0pt}{40pt}\par\vfill   % an empty line keeps the page layout in place
  \else
    \@for\academica@banner:=\academica@banners\do{%
      \airybanner[width=\textwidth]{\academica@banner}\par}%
    \vskip 5em plus 1fill
  \fi}

\renewcommand\maketitle{%
  \newgeometry{top=2cm, bottom=2cm, left=2.5cm, right=2.5cm}%
  \begin{titlepage}
    \centering\parskip=0pt
    \academica@bannerlist
    {\large\textsc{\textcolor{accentdark}{\airy@overtitle}}\par}
    \vskip 2em plus 1fill
    {\fontsize{30}{36}\selectfont\bfseries\@title\par}
    \vskip 3em
    {\Large\textsi{\airy@subtitle}\par}
    \vskip 5em plus 1fill
    % authors on the left, supervisors on the right
    {\large
      \parbox[t]{0.46\linewidth}{\raggedright
        \airypeople{\authorname}{\authorsname}{\@author}}%
      \hfill
      \parbox[t]{0.46\linewidth}{\raggedleft\airysupervisors}}
    \par\vskip 2em plus 1fill
    {\large\@date}\par
  \end{titlepage}%
  \restoregeometry
  \setcounter{page}{2}%   `titlepage' starts again from 1 in oneside
  % back of the title page
  {\parindent=0pt
   \airyfield{\institutecontactsname}{\airy@institutecontacts}%
   \airyfield{\authorcontactsname}{\airy@authorcontacts}%
   \vfill
   \textit{\airy@rights}}}

%=============================================================================
% Table of contents
%
%   [ Part      I ]  Title ______________________ Page 1 ____
%   [ Chapter   1 ]  Title ______________________ Page 3 ____
%              1.1   Section                               3
%                 o  Subsection                            4
%
% All boxes have the width of the widest label (Chapter 99, Appendix M,
% Part VIII), measured at \begin{document}. After \appendix the boxes read
% `Appendix'.
%=============================================================================
\contentsmargin{0pt}

\newcommand\academica@boxfont{\Large\scshape\bfseries}
\newlength\academica@labelwidth   % text inside the box
\newlength\academica@indent       % box and the space after it

\newcommand\academica@fit[1]{%
  \settowidth\@tempdima{\academica@boxfont #1}%
  \ifdim\@tempdima>\academica@labelwidth \setlength\academica@labelwidth\@tempdima\fi}
\AtBeginDocument{%
  \setlength\academica@labelwidth{0pt}%
  \academica@fit{\chaptername\ 99}%
  \academica@fit{\appendixname\ M}%
  \academica@fit{\partname\ VIII}%
  \setlength\academica@indent{\dimexpr\academica@labelwidth+0.4cm+0.8em\relax}}

\def\academica@chapterword{\chaptername}
\newcommand\academica@appendixword{\def\academica@chapterword{\appendixname}}
\let\academica@appendix\appendix
\renewcommand\appendix{%
  \academica@appendix
  \addtocontents{toc}{\protect\academica@appendixword}}

% \academica@box{<fill>}{<text colour>}{<word>}: rounded box with word and number
\newcommand\academica@box[3]{%
  \tikz[baseline=(b.base)]\node[fill=#1, text=#2, rounded corners=3pt,
      inner xsep=0.2cm, inner ysep=4pt, anchor=base west] (b)
    {\academica@boxfont\makebox[\academica@labelwidth][l]{#3\hfill\thecontentslabel}};}

% line, page number, and a rule running into the margin
\newcommand\academica@leader{%
  \ifacademica@tocpage
    \hspace{0.5em}\titlerule\hspace{0.5em}%
    \pagename\ \thecontentspage
    \tikz[overlay]\draw[airyfg, line width=0.4pt] (4pt,0.2pt) -- (4cm,0.2pt);%
  \fi}

% black text, which reads on the pastel blue in both themes
\titlecontents{part}[\academica@indent]
  {\addvspace{40pt}\large\scshape\bfseries}
  {\contentslabel[\academica@box{blue}{black}{\partname}]{\academica@indent}}
  {}
  {\academica@leader}

\titlecontents{chapter}[\academica@indent]
  {\addvspace{22pt}\large\scshape\bfseries}
  {\contentslabel[\academica@box{accent}{white}{\academica@chapterword}]{\academica@indent}}
  {}
  {\academica@leader}

\titlecontents{section}[\academica@indent]
  {\addvspace{2pt}}{\contentslabel{2pc}}{}{\hfill\small\thecontentspage}
\titlecontents{subsection}[\academica@indent]
  {\addvspace{2pt}}{{\scriptsize$\circ$}\quad\small}{}{\hfill\small\thecontentspage}
\titlecontents{figure}[\academica@indent]
  {\addvspace{2pt}}{\contentslabel{2pc}}{}{\hfill\small\thecontentspage}
\titlecontents{table}[\academica@indent]
  {\addvspace{2pt}}{\contentslabel{2pc}}{}{\hfill\small\thecontentspage}
\contentsuse{lstlisting}{lol}
\titlecontents{lstlisting}[\academica@indent]
  {\addvspace{2pt}}{\contentslabel{2pc}}{}{\hfill\small\thecontentspage}

% Title of the contents and of the lists: a box running into the right margin.
\newcommand\academica@listfont{\Huge\scshape\bfseries}
\newcommand\academica@listtitle[1]{%
  \settowidth\@tempdima{\academica@listfont #1}%
  % \@tempdimb: from the text to the right edge of the paper
  \@tempdimb=\dimexpr\paperwidth-\textwidth-\hoffset-1in-\oddsidemargin\relax
  \if@twoside\ifodd\c@page\else
    \@tempdimb=\dimexpr\paperwidth-\textwidth-\hoffset-1in-\evensidemargin\relax
  \fi\fi
  \begin{tikzpicture}[overlay]
    \path[fill=accent, rounded corners=6pt]
      (\textwidth-\@tempdima-1.5em, -0.65cm) rectangle (\textwidth+\@tempdimb+6pt, 1cm);
    \node[anchor=base east, inner sep=0pt, text=white] at (\textwidth,0) {\academica@listfont #1};
  \end{tikzpicture}}

% \academica@list{<title>}{<file extension>}: on a new page, like a chapter.
\newcommand\academica@list[2]{%
  \cleardoublepage\thispagestyle{empty}\markboth{#1}{}%
  \vspace*{45.5pt}%
  \noindent\academica@listtitle{#1}\par
  \vspace{40pt}%
  \@starttoc{#2}}
\renewcommand\listoffigures{\academica@list{\listfigurename}{lof}}
\renewcommand\listoftables{\academica@list{\listtablename}{lot}}
\NewDocumentCommand\listoflistings{}{\academica@list{\lstlistlistingname}{lol}}

% The contents is followed by the lists that are not empty, together on the
% next right-hand page: the first list opens it, the others follow under it.
\newif\ifacademica@firstlist
\newcommand\academica@nextlist[2]{%
  \ifacademica@firstlist
    \academica@list{#1}{#2}%
    \academica@firstlistfalse
  \else
    \par\vspace{4em}%
    \noindent\academica@listtitle{#1}\par
    \vspace{2.5em}%
    \@starttoc{#2}%
  \fi}
\renewcommand\tableofcontents{%
  \academica@list{\contentsname}{toc}%
  \academica@firstlisttrue
  \iftotalfigures\academica@nextlist{\listfigurename}{lof}\fi
  \iftotaltables\academica@nextlist{\listtablename}{lot}\fi
  \iftotallstlistings\academica@nextlist{\lstlistlistingname}{lol}\fi}

%=============================================================================
% Bibliography: an unnumbered chapter, listed in the contents. biblatex
% prints the heading only when there is something to list.
%=============================================================================
\defbibheading{academica}{%
  \chapter*{\textcolor{accentmedium}{\bibname}}%
  \markboth{\bibname}{}%
  \addcontentsline{toc}{chapter}{\bibname}}
\newcommand\references{\printbibliography[heading=academica]}

\endinput
