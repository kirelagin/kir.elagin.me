{-
   This is free and unencumbered software released into the public domain.
   See <https://unlicense.org/>.

   -- Kirill Elagin <https://kir.elagin.me/>
-}

{-# LANGUAGE OverloadedStrings #-}

import Control.Applicative (empty)
import Data.Aeson ((.:), (.:?), FromJSON (parseJSON), withObject)
import Data.Binary (Binary)
import Data.Maybe (fromMaybe)
import Data.String (fromString)
import GHC.Generics (Generic)
import Hakyll

import Edu qualified
import Util (noExt, pageCompiler, pageBackHome, pageTitle, yamlCompiler)

conf :: Configuration
conf = defaultConfiguration { providerDirectory = "pages"
                            , destinationDirectory = "_site"
                            , deployCommand = "firebase deploy"
                            , storeDirectory = ".cache"
                            , tmpDirectory = ".cache/tmp"
                            }

main :: IO ()
main = hakyllWith conf $ do
    match (fromList ["404.html", "favicon.ico", "favicon.png", "humans.txt", "robots.txt"]) $ do
      route   idRoute
      compile copyFileCompiler

    match (fromList ["cv.pdf"]) $ do
      route   idRoute
      compile copyFileCompiler


    match "profiles.yaml" $
      compile (yamlCompiler @[Profile])

    match "index.html" $ do
        route idRoute
        compile $ do
            profiles <-
              load "profiles.yaml" >>=
              withItemBody (pure . filter important) >>=
              loadAndApplyTemplate "templates/profiles-items.html" profilesContext

            getResourceBody
                >>= applyAsTemplate (constField "profiles" $ itemBody profiles)
                >>= loadAndApplyTemplate "templates/default.html" defaultContext
                >>= relativizeUrls

    match ("css/**" .||. "js/**" .||. "img/**") $ do
      route   idRoute
      compile compressCssCompiler

    create ["profiles.html"] $ do
        route noExt
        compile $ loadBody "profiles.yaml"
              >>= makeItem
              >>= loadAndApplyTemplate "templates/profiles-items.html" profilesContext
              >>= loadAndApplyTemplate "templates/profiles.html" defaultContext
              >>= pageCompiler (pageTitle "Other profiles" <> pageBackHome)

    Edu.rules

    {- Boring -}
    match "templates/**" $ compile templateCompiler


--------------------------------------------------------------------------------

data Profile = Profile { title :: String
                       , url :: String
                       , important :: Bool
                       , icon :: Maybe String
                       }
  deriving stock Generic
  deriving anyclass Binary

instance Writable [Profile] where
  write _ _ = pure ()

instance FromJSON Profile where
  parseJSON = withObject "Profile" $ \v -> Profile
    <$> v .: "title"
    <*> v .: "url"
    <*> (fromMaybe False <$> v .:? "important")
    <*> v .:? "icon"

profilesContext :: Context [Profile]
profilesContext = listFieldWith "profiles" profileContext (pure . f) <> missingField
  where
    f :: Item [Profile] -> [Item Profile]
    f = map (\p@Profile{title} -> Item (fromString $ "profile/" <> title) p) . itemBody

    profileContext :: Context Profile
    profileContext = mconcat
      [ field "title" (return . title . itemBody)
      , field "url" (return . url . itemBody)
      , field "icon" (maybe empty return . icon . itemBody)
      ] <> missingField
