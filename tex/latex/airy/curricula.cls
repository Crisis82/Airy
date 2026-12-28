%% curricula.cls - Airy class for a CV, designed for one page, based on `article'.
%% Copyright 2026 Filippo Merlo. https://github.com/Crisis82/airy
%% Released under the LaTeX Project Public License 1.3c.
%%
%% Options:
%%   public   hide the private links (the keys with a star, e.g. phone*)
%%   dark     light text on a dark page
%%   ats      plainer for job portals: headings above the sections, dates
%%            after the role, links written in full (github.com/name), no
%%            icons and no photo
%%
%% Commands (see examples/curricula/example.tex):
%%   \cvheader{first=, last=, tagline=, location=, photo=, keywords=,
%%             email=, phone=, web=, github=, gitlab=, linkedin=, orcid=,
%%             scholar=, ctftime=}       a star makes a link private: phone*=
%%   \begin{cvsection}{Title} ... \end{cvsection}
%%   \begin{cventry}{role=, org=, place=, dates=} description \end{cventry}
%%   \cvedu{degree=, school=, dates=, grade=, thesis=, thesis-url=,
%%          supervisors=, courses=, note=}
%%   \begin{cvproject}{name=, url=, tags=} description \end{cvproject}
%%   \cvskill{Label}{values}
%%   \cvlang[certificate url]{Language}{Level}
%%   \cvpublications[Title]   the entries cited with \nocite, newest first
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesClass{curricula}[2026/12/28 v0.9.0 Airy class for CVs]

\newif\ifcv@public
\newif\ifcv@ats
\DeclareKeys{
  public.if    = cv@public,
  ats.if       = cv@ats,
  dark.code    = \PassOptionsToPackage{dark}{airy},
  unknown.code = \PassOptionsToClass{\CurrentOption}{article},
}
\ProcessKeyOptions

% A tagged PDF: it records the reading order and the role of each piece of
% text, and writes real spaces between words, so that parsers don't read two
% words as one. Tagging comes from LaTeX's \DocumentMetadata, which refuses
% to run once \documentclass has started. Before `article' is loaded it still
% works, so we hide \documentclass for a moment. A \DocumentMetadata in the
% document wins.
\IfDocumentMetadataTF{}{%
  \let\cv@documentclass\documentclass
  \let\documentclass\relax
  \DocumentMetadata{tagging=on}%
  \makeatletter   % \DocumentMetadata ends with \makeatother
  \let\documentclass\cv@documentclass}

\LoadClass[10pt,a4paper]{article}

\RequirePackage[top=1.6cm, bottom=1.5cm, left=1.7cm, right=1.7cm]{geometry}
\RequirePackage{airy}
\RequirePackage{microtype}
\RequirePackage{setspace}
\RequirePackage{ragged2e}
\RequirePackage{xstring}
\RequirePackage{etoolbox}

\ExecuteBibliographyOptions{sorting=ydnt}   % publications: newest first

\setstretch{1.12}
\setlength{\parindent}{0pt}
\setlength{\parskip}{0pt}
\pagestyle{empty}

% Ragged right and no hyphenation: easier to read and to parse.
\hyphenpenalty=10000
\exhyphenpenalty=10000

% Spaces between words may stretch but never shrink: a shrunk space is so
% narrow that copy and paste or a parser reads two words as one.
\AddToHook{selectfont}{\fontdimen4\font=\z@}

% Only glue (a space, \hspace) gives a real space in the tagged text, which
% parsers read; a kern such as \enspace or a bare \hfill gives none. So gaps
% between words are \hspace, and a \space comes before every \hfill.

% Two more Piuma weights besides the ExtraLight text: Light (the semibold of
% airy) and Regular.
\let\cvlight\airysemibold
\ifairypiuma
  \newfontface\cvregular{Piuma-Regular.otf}
\else
  \let\cvregular\bfseries
\fi

%=============================================================================
% Colours
%=============================================================================
\colorlet{cvaccent}{accentmedium}
\ifairydark
  \definecolor{cvbody}    {HTML}{E6E6EE}   % text of the entries
  \definecolor{cvsub}     {HTML}{A0A0B4}   % secondary text
  \definecolor{cvsubdark} {HTML}{C4C4D6}   % secondary text, stronger
  \definecolor{cvhairline}{HTML}{3A3A46}   % vertical bar of the sections
  \definecolor{cvsep}     {HTML}{6A6C80}   % bars between links (ats)
\else
  \definecolor{cvbody}    {HTML}{1A1A24}
  \definecolor{cvsub}     {HTML}{66667E}
  \definecolor{cvsubdark} {HTML}{565870}
  \definecolor{cvhairline}{HTML}{DCDCE8}
  \definecolor{cvsep}     {HTML}{B4B6CC}
\fi

\hypersetup{urlcolor=cvaccent, linkcolor=cvaccent, pdfsubject={Curriculum Vitae}}

% Tagging replaces the lists with LaTeX's tagged ones, which read the classic
% settings, given here at the start of a list.
\renewcommand\labelitemi{\textcolor{cvaccent}{\textbullet}}
\AddToHook{env/itemize/begin}{%
  \setlength\leftmargini{1em}%
  \def\@listi{\leftmargin\leftmargini \topsep 1pt \partopsep 0pt \parsep 0pt \itemsep 0pt}}

% Between items on a line: a comma, which every parser reads as a separator.
\newcommand\dsep{\textcolor{cvsub}{,\space}}

%=============================================================================
% Icons
%=============================================================================
% Every icon of fontawesome carries a hidden text, its name ("Envelope",
% "Phone"...), which job portals would read mixed with the e-mail and the
% number. Here it is replaced when the icon font is loaded: the icons between
% the links read as a bar, and the profile icons also as the start of the
% address, so that a parser reads `e-mail | phone | site | github.com/name'
% while the page shows the icons. Every other icon reads as a space.
% The thin space after an icon is part of its width, so that no space is read
% between github.com/ and the name.
\directlua{
  local read_as = {
    [0xF095] = " | ",                    % phone
    [0xF0AC] = " | https://",            % globe (web): a bare site is hard to spot
    [0xF09B] = " | github.com/",
    [0xF296] = " | gitlab.com/",
    [0xF08C] = " | linkedin.com/in/",
    [0xF8D2] = " | orcid.org/",
    [0xF19D] = " | ",                    % graduation cap (scholar)
    [0xF024] = " | ",                    % flag (ctftime)
  }
  local function utf16(text)   % ASCII text only, as in read_as
    return (text:gsub(".", function(c) return string.format("\csstring\%04X", c:byte()) end))
  end
  luatexbase.add_to_callback("luaotfload.patch_font", function(font)
    local name = string.lower((font.psname or "") .. (font.fullname or ""))
    if name:find("awesome", 1, true) then
      local gap = (font.parameters.quad or font.size) // 6
      for code, char in pairs(font.characters) do
        char.tounicode = utf16(read_as[code] or " ")
        char.width = (char.width or 0) + gap
      end
    end
  end, "curricula.readable_icons")
}
\RequirePackage{fontawesome5}   % after the callback, which acts on fonts loaded later
\ifcv@ats
  \newcommand\cvicon[1]{}   % ats: no icons at all
\else
  \newcommand\cvicon[1]{#1}
\fi

%=============================================================================
% Links
%=============================================================================
% \cv@url{<url>} sets \cv@href (the link, with https:// added if missing) and
% \cv@show (the text shown, without https:// and www.).
\newcommand\cv@url[1]{%
  \IfSubStr{#1}{:}{\def\cv@href{#1}}{\def\cv@href{https://#1}}%
  \StrDel{#1}{https://}[\cv@show]%
  \StrDel{\cv@show}{http://}[\cv@show]%
  \StrDel{\cv@show}{www.}[\cv@show]}
% \cv@linkto{<text>}: the text as a link to \cv@href
\newcommand\cv@linkto[1]{\expandafter\href\expandafter{\cv@href}{#1}}

% \cvdeflink{<key>}{<icon>}{<link prefix>} makes the keys <key>= and <key>*=
% of \cvheader. The value is shown as it is and added to the prefix for the
% link. A starred key is private: hidden by `public', otherwise it replaces
% the plain one. Links appear in the order they are written.
\def\cv@links{}
\newcommand\cvdeflink[3]{%
  \@namedef{cv@icon@#1}{#2}%
  \@namedef{cv@prefix@#1}{#3}%
  \pgfkeys{/cv/header/#1/.code  = {\cv@addlink{#1}{##1}},
           /cv/header/#1*/.code = {\ifcv@public\else\cv@addlink{#1}{##1}\fi}}}
\newcommand\cv@addlink[2]{%
  \if\relax\detokenize{#2}\relax\else   % an empty value adds no link
    \ifinlist{#1}{\cv@links}{}{\listadd\cv@links{#1}}%
    \@namedef{cv@link@#1}{#2}%
  \fi}

\cvdeflink{email}   {\faEnvelope}     {mailto:}
\cvdeflink{phone}   {\faPhone}        {tel:}
\cvdeflink{web}     {\faGlobe}        {https://}
\cvdeflink{github}  {\faGithub}       {https://github.com/}
\cvdeflink{gitlab}  {\faGitlab}       {https://gitlab.com/}
\cvdeflink{linkedin}{\faLinkedin}     {https://www.linkedin.com/in/}
\cvdeflink{orcid}   {\faOrcid}        {https://orcid.org/}
\cvdeflink{scholar} {\faGraduationCap}{https://scholar.google.com/citations?user=}
\cvdeflink{ctftime} {\faFlag}         {https://ctftime.org/}

% one link: icon and clickable text (spaces are removed from phone numbers).
% With `ats' a web link shows its whole address, so that a parser knows which
% profile it is, and a bar separates the links, so that a phone number never
% runs into the next item.
\newif\ifcv@firstlink
\newcommand\cv@printlink[1]{%
  \ifcv@ats\ifcv@firstlink\else\textcolor{cvsep}{\hspace{.5em}|\hspace{.5em}}\allowbreak\fi\fi
  \global\cv@firstlinkfalse
  \letcs\cv@value{cv@link@#1}%
  \edef\cv@target{\csname cv@prefix@#1\endcsname\unexpanded\expandafter{\cv@value}}%
  \ifstrequal{#1}{phone}{\StrDel{\cv@target}{ }[\cv@target]}{}%
  \ifcv@ats\IfBeginWith{\cv@target}{https://}{\cv@url{\cv@target}\let\cv@value\cv@show}{}\fi
  \mbox{\textcolor{cvsub}{\cvicon{\csname cv@icon@#1\endcsname}}%
    \expandafter\href\expandafter{\cv@target}{\textcolor{cvsub}{\small\cv@value}}}%
  \ifcv@ats\else\enspace\allowbreak\fi}   % the next icon reads as a bar

%=============================================================================
% Header
%=============================================================================
\pgfkeys{
  /cv/header/.is family, /cv/header,
  first/.store in    = \cv@first,
  last/.store in     = \cv@last,
  tagline/.store in  = \cv@tagline,
  location/.store in = \cv@location,
  photo/.store in    = \cv@photo,
  keywords/.store in = \cv@keywords,
  .unknown/.code     = {\ClassError{curricula}
    {Unknown \string\cvheader\space key `\pgfkeyscurrentname'}{}},
}

\newcommand\cvheader[1]{%
  \def\cv@first{}\def\cv@last{}\def\cv@tagline{}\def\cv@location{}%
  \def\cv@photo{}\def\cv@keywords{}\def\cv@links{}%
  \pgfkeys{/cv/header,#1}%
  \ifcv@ats\def\cv@photo{}\fi   % parsers skip photos, and many countries prefer none
  \hypersetup{pdfauthor={\cv@first\space\cv@last},
    pdftitle={\cv@first\space\cv@last\space--\space Curriculum Vitae},
    pdfkeywords={\cv@keywords}}%
  \noindent
  \begin{minipage}[c]{\ifx\cv@photo\@empty\linewidth\else 0.76\linewidth\fi}\raggedright
    {\tagpdfsetup{para/tagging=false}%   the line holds only the heading
     \cv@heading{1}{{\fontsize{28pt}{30pt}\selectfont
       \cv@first\hspace{.5em}{\cvlight\textcolor{cvaccent}{\cv@last}}}}\par}%
    \vspace{5pt}%
    \ifx\cv@tagline\@empty\else{\small\textcolor{cvsub}{\cv@tagline}}\par\vspace{4pt}\fi
    \vspace{10pt}%
    \ifx\cv@location\@empty\else
      \textcolor{cvsub}{\cvicon{\faMapMarker}\small\cv@location}\par
      \vspace{2pt}%
    \fi
    \global\cv@firstlinktrue
    \forlistloop\cv@printlink\cv@links
  \end{minipage}%
  \ifx\cv@photo\@empty\else
    % round photo on the right
    \hfill
    \begin{minipage}[c]{0.17\linewidth}\centering
      \begin{tikzpicture}
        \clip (0,0) circle (1.3cm);
        \node at (0,0) {\includegraphics[width=2.6cm, alt={Photo of \cv@first\space\cv@last}]{\cv@photo}};
      \end{tikzpicture}
    \end{minipage}%
  \fi
  \par\vspace{8pt}%
  {\color{accent}\rule{\linewidth}{1.2pt}}\par   % accent, softer than the links, so the rule stays light
  \vspace{3pt}}

%=============================================================================
% Sections
%=============================================================================
% Default: title on the left | thin bar | content. The title is written
% before the content, so a parser reads them in order. A section is kept on
% one page.
% With `ats': title on its own line above the content, which every parser
% reads as a heading.
% \cv@heading{<level>}{<text>}: tags the text as a heading (H1, H2) in the
% PDF structure, which is how parsers and AI tools tell where a section starts.
\ExplSyntaxOn
\cs_new_protected:Npn \cv@heading #1#2
  {
    \tag_mc_end_push:
    \tag_struct_begin:n { tag = H#1 }
    \tag_mc_begin:n { }
    #2
    \tag_mc_end:
    \tag_struct_end:
    \tag_mc_begin_pop:n { }
  }
% A section is a Sect element: without it the content of the saved box ends
% up outside the document structure.
\cs_new_protected:Npn \cv@sectbegin { \tag_struct_begin:n { tag = Sect } }
\cs_new_protected:Npn \cv@sectend { \tag_struct_end: }
\ExplSyntaxOff

\newcommand\cv@sectiontitle[1]{\cv@heading{2}{\textcolor{cvaccent}{\fontsize{8.5pt}{8.5pt}\selectfont
  \textls[70]{\cvregular\MakeUppercase{#1}}}}}

\newlength\cvlabelwidth \setlength\cvlabelwidth{2.4cm}   % used without ats
\ifcv@ats
\NewDocumentEnvironment{cvsection}{m}
  {\par\vspace{6pt}%
   \cv@sectbegin
   {\tagpdfsetup{para/tagging=false}%   the title line holds only the heading
    \noindent
    \cv@sectiontitle{#1}%
    \hspace{.5em}\textcolor{cvhairline}{\leaders\hrule height 2.9pt depth -2.2pt\hfill}\par}%
   \nopagebreak[4]%   never a title alone at the bottom of a page
   \vspace{2pt}\RaggedRight\small}
  {\par\cv@sectend}
\else
\newlength\cv@gap \setlength\cv@gap{6pt}   % on each side of the bar
\newsavebox\cv@label
\newsavebox\cv@content
\NewDocumentEnvironment{cvsection}{m}
  {\par\vspace{8pt}%
   \cv@sectbegin
   \sbox\cv@label{\cv@sectiontitle{#1}}%   the heading first, so it comes first in the structure
   \begin{lrbox}{\cv@content}%
   \begin{minipage}[t]{\dimexpr\textwidth-\cvlabelwidth-2\cv@gap-0.7pt\relax}\RaggedRight\small}
  {\vspace{2pt}\end{minipage}\end{lrbox}%
   {\tagpdfsetup{para/tagging=false}%   the line only places the boxes
   \noindent
   \hbox to \cvlabelwidth{\hfill\raisebox{0pt}[0pt][0pt]{\usebox\cv@label}}%
   \hspace{\cv@gap}%
   \raisebox{-\dp\cv@content}[0pt][0pt]{%
     \textcolor{cvhairline}{\rule{0.7pt}{\dimexpr\ht\cv@content+\dp\cv@content}}}%
   \hspace{\cv@gap}%
   \usebox{\cv@content}%
   \par}%
   \cv@sectend
   \vspace{2pt}}
\fi

%=============================================================================
% Entries
%=============================================================================
% All entries share one set of keys; each entry starts with all keys empty.
\pgfkeys{
  /cv/entry/.is family, /cv/entry,
  role/.store in        = \cv@role,
  org/.store in         = \cv@org,
  place/.store in       = \cv@place,
  dates/.store in       = \cv@dates,
  degree/.store in      = \cv@degree,
  school/.store in      = \cv@school,
  grade/.store in       = \cv@grade,
  thesis/.store in      = \cv@thesis,
  thesis-url/.store in  = \cv@thesisurl,
  supervisors/.store in = \cv@supervisors,
  courses/.store in     = \cv@courses,
  note/.store in        = \cv@note,
  name/.store in        = \cv@name,
  url/.store in         = \cv@link,
  tags/.store in        = \cv@tags,
  .unknown/.code        = {\ClassError{curricula}
    {Unknown entry key `\pgfkeyscurrentname'}{}},
}
\newcommand\cv@keys[1]{%
  \def\cv@role{}\def\cv@org{}\def\cv@place{}\def\cv@dates{}%
  \def\cv@degree{}\def\cv@school{}\def\cv@grade{}\def\cv@thesis{}%
  \def\cv@thesisurl{}\def\cv@supervisors{}\def\cv@courses{}\def\cv@note{}%
  \def\cv@name{}\def\cv@link{}\def\cv@tags{}%
  \pgfkeys{/cv/entry,#1}}

% \cv@titleline{<title>}: the title and the dates on one line; with `ats' the
% dates follow the title after a bar, so that a parser keeps them together.
\newcommand\cv@titleline[1]{%
  \noindent{\cvregular #1}%
  \ifx\cv@dates\@empty\else
    \ifcv@ats\textcolor{cvsep}{\hspace{.5em}|\hspace{.5em}}\else\space\hfill\fi
    \textcolor{cvsub}{\small\cv@dates}%
  \fi\par}

% \begin{cventry}{role=, org=, place=, dates=} description \end{cventry}
\NewDocumentEnvironment{cventry}{m +b}{%
  \cv@keys{#1}%
  \cv@titleline{\cv@role}
  \vspace{-2pt}%
  {\small\textcolor{cvsub}{\cv@org}}%
  \ifx\cv@place\@empty\else{\small\dsep\textcolor{cvsub}{\cv@place}}\fi
  \if\relax\detokenize{#2}\relax\else\par\vspace{1pt}{\color{cvbody}\small #2}\fi
  \par\vspace{5pt}}{}

% \cvedu{degree=, school=, dates=, grade=, thesis=, thesis-url=, supervisors=,
%        courses=, note=}
\newcommand\cvedu[1]{%
  \cv@keys{#1}%
  \cv@titleline{\cv@degree}
  \vspace{-2pt}%
  {\small\textcolor{cvsub}{\cv@school}%
   \ifx\cv@grade\@empty\else   % after a comma, which parsers read as the end of the school
     \dsep\mbox{\textcolor{cvsub}{\gradename: }\textcolor{cvsubdark}{\cvregular\cv@grade}}%
   \fi}\par
  \ifx\cv@note\@empty\else{\footnotesize\textcolor{cvbody}{\cv@note}}\par\fi
  \ifx\cv@thesis\@empty\else
    \vspace{1pt}%
    {\small\textcolor{cvbody}{\thesisname: }%
     \ifx\cv@thesisurl\@empty
       \textcolor{cvbody}{\textit{\cv@thesis}}%
     \else   % the title is the link
       \expandafter\cv@url\expandafter{\cv@thesisurl}%
       \cv@linkto{\textcolor{cvaccent}{\textit{\cv@thesis}}}%
     \fi}\par
  \fi
  \ifx\cv@supervisors\@empty\else
    {\footnotesize\textcolor{cvsub}{\supervisorname: \cv@supervisors}}\par\fi
  \ifx\cv@courses\@empty\else
    {\footnotesize\textcolor{cvsub}{\coursesname: \cv@courses}}\par\fi
  \vspace{5pt}}

% \begin{cvproject}{name=, url=, tags=} description \end{cvproject}
\NewDocumentEnvironment{cvproject}{m +b}{%
  \cv@keys{#1}%
  \noindent{\cvregular\cv@name}%
  \ifx\cv@link\@empty\else
    \expandafter\cv@url\expandafter{\cv@link}%
    \space\hfill\cv@linkto{\textcolor{cvsub}{\ttfamily\footnotesize\cv@show}}%
  \fi\par
  \vspace{-2pt}%
  \if\relax\detokenize{#2}\relax\else{\color{cvbody}\small #2}\par\fi
  \ifx\cv@tags\@empty\else{\footnotesize\textcolor{cvsub}{\cv@tags}}\par\fi
  \vspace{5pt}}{}

% \cvskill{Label}{values}: one line `Label: values', which parsers keep together.
\newcommand\cvskill[2]{%
  \noindent{\small{\cvlight #1:} #2}\par\vspace{3pt}}

% \cvlang[certificate url]{Language}{Level}: `Language: Level', kept on one line
\NewDocumentCommand\cvlang{o m m}{%
  \mbox{{\cvlight #2:}\hspace{.5em}{\small\textcolor{cvsub}{#3}}%
    \IfValueT{#1}{\cv@url{#1}\hspace{.5em}%
      {\small\cv@linkto{\textcolor{cvaccent}{\cvicon{\faDownload}\certificatename}}}}}}

% \cvpublications[Title]: the .bib entries listed with \nocite{...}
\renewcommand*\bibfont{\small}
\NewDocumentCommand\cvpublications{O{\publicationsname}}{%
  \begin{cvsection}{#1}
    \printbibliography[heading=none]
  \end{cvsection}}

%=============================================================================
% GDPR consent line, at the bottom of the page; \renewcommand\gdprtext{}
% leaves it out
%=============================================================================
\AtEndDocument{%
  \ifx\gdprtext\@empty\else
    \vfill
    {\centering\scriptsize\textcolor{cvsub}{\gdprtext}\par}%
  \fi}

\endinput
