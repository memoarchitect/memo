/* SysML v2 Domain Library for AADL:
 * references:
 * SAE AS-5506/2 AADL 2.3 annex B.3
 * OMG SysML 2.0 formal/2025-09-03 */

package Data_Model {
	
	private import SI::*;
    
    attribute def Data_Size :> StorageCapacityUnit;
	
	enum def Number_Representation_enum {
	  enum Signed;
	  enum Unsigned;
    }

	alias Signed for Number_Representation_enum::Signed;
	alias Unsigned for Number_Representation_enum::Unsigned;

    attribute def Number_Representation :> Number_Representation_enum;
	
	enum def IEEE754_Precision {
		enum Simple;
		enum Double;	
	}
	
	// To be completed
}