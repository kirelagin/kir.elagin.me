{-
   This is free and unencumbered software released into the public domain.
   See <https://unlicense.org/>.

   -- Kirill Elagin <https://kir.elagin.me/>
-}

{-# LANGUAGE OverloadedStrings #-}

module Util ( noExt
            , pageCompiler
            , pageTitle, pageBack, pageBackHome
            ) where

import Data.Monoid ((<>))
import Hakyll.Core.Compiler (Compiler)
import Hakyll.Core.Identifier (toFilePath)
import Hakyll.Core.Item (Item)
import Hakyll.Core.Routes (Routes, customRoute)
import Hakyll.Web.Html.RelativizeUrls (relativizeUrls)
import Hakyll.Web.Template (loadAndApplyTemplate)
import Hakyll.Web.Template.Context (Context, defaultContext
                                   , constField, bodyField
                                   , missingField)
import System.FilePath ( splitFileName, dropExtension
                       , (</>)
                       )


-----

noExt :: Routes
noExt = customRoute $ fixPath . toFilePath
  where fixPath p = let (dir, file) = splitFileName p
                        name = dropExtension file
                    in dir </> name </> "index.html"

-----

pageCompiler :: Context String -> Item String -> Compiler (Item String)
pageCompiler ctx item = return item
    >>= loadAndApplyTemplate "templates/page.html" (ctx <> pageDefaultContext)
    >>= loadAndApplyTemplate "templates/default.html" (ctx <> defaultContext)
    >>= relativizeUrls
  where
    pageDefaultContext :: Context String
    pageDefaultContext = constField "nav_back_url"   "../"
                      <> constField "nav_back_title" "back"
                      <> bodyField "body"
                      <> missingField

pageTitle :: String -> Context String
pageTitle title = constField "title" title

pageBack :: (String -> Context String) -> (String -> Context String ) -> Context String
pageBack backUrl backTitle = backUrl   "nav_back_url"
                          <> backTitle "nav_back_title"

pageBackHome :: Context String
pageBackHome = pageBack (flip constField "/") (flip constField "home")
