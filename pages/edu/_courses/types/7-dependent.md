---
title: Dependent types
---


❓


Agda installation
------------------

1.  Install [stack]
2.  `stack setup`
3.  `stack install Agda`
4.  Install [Emacs]
5.  Make sure `agda-mode` is on `$PATH`
6.  `agda-mode setup`
7.  Save the sample agda file as `Test.agda`
8.  Open `Test.agda` with Emacs
9.  Press `Ctrl+C Ctrl+L`
10. Make sure the file became colourful


Agda sample file
-----------------

~~~~agda
module Test where
data Empty : Set where
~~~~


 [stack]: https://www.haskellstack.org/
 [Emacs]: https://www.gnu.org/software/emacs/
