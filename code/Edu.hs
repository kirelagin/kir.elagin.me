-- SPDX-FileCopyrightText: 2021 Kirill Elagin <https://kir.elagin.me/>
--
-- SPDX-License-Identifier: CC0-1.0

{-# LANGUAGE OverloadedStrings #-}

module Edu (rules) where

import Hakyll
import System.FilePath ((</>), takeFileName, takeDirectory)

import Util

rules :: Context String -> Rules ()
rules siteCtx = do
    match "edu/_courses/*/course.md" $ do
      compile pandocCompiler

    match "edu/_courses/*/*-*.md" $ lectureRules siteCtx

    match ("edu/_courses/*/*" .&&. complement "edu/_courses/*/*.md") $ do
      route $ gsubRoute "_courses/" (const "")
      compile copyFileCompiler

    match "edu/index.html" $ do
      route idRoute
      compile $ getResourceBody
            >>= indexCompiler
            >>= pageCompiler (siteCtx <> pageBackHome)

lectureRules :: Context String -> Rules ()
lectureRules siteCtx = do
    route lectureRoute
    compile $ pandocCompiler
          >>= loadAndApplyTemplate "templates/edu/lecture.html" ctx
          >>= pageCompiler (siteCtx <> ctx)
  where
    lectureRoute :: Routes
    lectureRoute = gsubRoute "_courses/" (const "") `composeRoutes` setExtension "html"

    ctx :: Context String
    ctx = pageBack (mapContext ("../#" ++) . courseIdField) courseTitleField
       <> defaultContext

courseIdField :: String -> Context String
courseIdField name = mapContext (takeFileName . takeDirectory) (pathField name)

courseTitleField :: String -> Context String
courseTitleField name = field name $ \item -> do
  let dir = takeDirectory . toFilePath . itemIdentifier $ item
  getMetadataField' (fromFilePath $ dir </> "course.md") "title"

indexCompiler :: Item String -> Compiler (Item String)
indexCompiler item = applyAsTemplate indexCtx item
  where
    indexCtx :: Context String
    indexCtx = listField "courses" courseCtx (loadAll "edu/_courses/*/course.md")

    courseCtx :: Context String
    courseCtx = courseIdField "id"
             <> listFieldWith "lectures" defaultContext courseLectures
             <> defaultContext

    courseLectures :: Item String -> Compiler [Item String]
    courseLectures course = do
      let dir = takeDirectory . toFilePath . itemIdentifier $ course
      loadAll . fromGlob $ dir </> "*-*.md"
