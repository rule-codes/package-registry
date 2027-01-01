import Coder
import IETF_RFC_3986
import IETF_RFC_9457
import JSON
import JSON_IETF_RFC_3986
import JSON_Macros
import Package
import Product_Macro

extension Package.Registry.Releases.Entry {

    @Coded(nulls: .omitted)
    @Memberwise
    struct Wire: JSON.Coded {

        let url: Coder::Coder.Text<IETF.RFC.`3986`.URI>?

        let problem: IETF.RFC.`9457`.Problem?
    }
}
