{-# LANGUAGE DeriveGeneric, OverloadedStrings #-}

import Control.Applicative (empty)
import qualified Data.Aeson
import Data.Aeson.Types
import Data.ByteString (ByteString)
import Data.Maybe (fromMaybe)
import Data.Monoid ((<>))
import Data.String (fromString)
import qualified Data.Yaml as Yaml
import GHC.Generics (Generic)
import Hakyll
import System.FilePath.Posix ( splitFileName, dropExtension
                             , (</>)
                             )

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

    match "index.html" $ do
        route idRoute
        compile $ do
            profiles <- loadBody (setVersion (Just "important") "profiles.yaml")

            getResourceBody
                >>= applyAsTemplate (constField "profiles" profiles)
                >>= loadAndApplyTemplate "templates/default.html" defaultContext
                >>= relativizeUrls

    match ("css/**" .||. "js/**" .||. "img/**") $ do
      route   idRoute
      compile compressCssCompiler

    match "profiles.yaml" $ version "all" $
      compile $ profilesCompiler
            >>= loadAndApplyTemplate "templates/profiles-items.html" profilesContext
    match "profiles.yaml" $ version "important" $
      compile $ profilesCompiler
            >>= withItemBody (return . filter important)
            >>= loadAndApplyTemplate "templates/profiles-items.html" profilesContext

    create ["profiles.html"] $ do
        route noExt
        compile $ loadBody (setVersion (Just "all") "profiles.yaml")
              >>= makeItem
              >>= loadAndApplyTemplate "templates/profiles.html" defaultContext
              >>= loadAndApplyTemplate "templates/page.html" defaultContext
              >>= loadAndApplyTemplate "templates/default.html"
                    (constField "title" "Other profiles" <> defaultContext)
              >>= relativizeUrls

    {- Boring -}
    match "templates/*" $ compile templateCompiler


--------------------------------------------------------------------------------

data Profile = Profile { title :: String
                       , url :: String
                       , important :: Bool
                       , icon :: Maybe String
                       }
instance FromJSON Profile where
  parseJSON (Object v) = Profile <$> v .: "title"
                                 <*> v .: "url"
                                 <*> (fromMaybe False <$> v .:? "important")
                                 <*> v .:? "icon"
  parseJSON invalid    = typeMismatch "Profile" invalid

profilesCompiler :: Compiler (Item [Profile])
profilesCompiler = getResourceBody >>= withItemBody (return . fromyaml . fromString)
  where
    fromyaml :: ByteString -> [Profile]
    fromyaml = either error id . Yaml.decodeEither

profilesContext :: Context [Profile]
profilesContext = listFieldWith "profiles" profileContext f <> missingField
  where
    f :: Item [Profile] -> Compiler [Item Profile]
    f = return . sequence

    profileContext :: Context Profile
    profileContext = mconcat
      [ field "title" (return . title . itemBody)
      , field "url" (return . url . itemBody)
      , field "icon" (maybe empty return . icon . itemBody)
      ] <> missingField

--------------------------------------------------------------------------------

noExt :: Routes
noExt = customRoute $ fixPath . toFilePath
  where fixPath p = let (dir, file) = splitFileName p
                        name = dropExtension file
                    in dir </> name </> "index.html"
