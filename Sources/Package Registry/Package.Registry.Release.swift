public import Coder
import Coder_Macros
public import IETF_RFC_3339
public import JSON
import JSON_IETF_RFC_3339
import JSON_Macros
import JSON_Version
public import Package
import Product_Macro
public import Version

extension Package.Registry {

    @Coded(nulls: .omitted)
    @Memberwise
    public struct Release: JSON.Coded, Hashable, Sendable {

        @Named("id")
        public let package: Identifier

        public let version: Version.Semantic

        public let resources: Resources

        public let metadata: Metadata

        @Default(nil)
        @Named("publishedAt")
        public let published: Coder::Coder.Text<IETF.RFC.`3339`.DateTime>?
    }
}
