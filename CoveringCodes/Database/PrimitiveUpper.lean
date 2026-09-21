import CoveringCodes.Database.Sources.Trivial
import CoveringCodes.Database.Sources.SmallCases
import CoveringCodes.Database.Sources.SmallExplicitUpper
import CoveringCodes.Database.Sources.QuaternaryHamming
import CoveringCodes.Database.Sources.QuaternaryRadiusTwo
import CoveringCodes.Database.Sources.BinaryHamming
import CoveringCodes.Database.Sources.ExtensionFieldHamming
import CoveringCodes.Database.Sources.TernaryGolay
import CoveringCodes.Database.Sources.HammingUpper
import CoveringCodes.Database.Sources.OctonaryFourTwo
import CoveringCodes.Database.Sources.TwoBlockCyclic
import CoveringCodes.Database.Sources.VanLaarhoven1989
import CoveringCodes.Database.Sources.K_8_10_4
import CoveringCodes.Database.Sources.KnownBounds

namespace CoveringCodes
namespace Database

private def primitiveUpperSources : List UpperBoundSource := [
  largeRadiusUpperSource,
  pigeonholeConstantUpperSource,
  binaryAntipodalUpperSource,
  radiusNMinusOneUpperSource,
  smallExplicitBinaryRepetition3UpperSource,
  smallExplicitTernary331UpperSource,
  smallExplicitTernaryHamming4UpperSource,
  smallExplicitBinaryFiveRadiusOneUpperSource,
  smallExplicitBinarySixRadiusOneUpperSource,
  smallExplicitBinaryHamming7UpperSource,
  smallExplicitBinarySevenRadiusTwoUpperSource,
  smallExplicitBinaryEightRadiusTwoUpperSource,
  smallExplicitBinaryNineRadiusThreeUpperSource,
  smallExplicitBinarySixRadiusTwoUpperSource,
  smallExplicitTernaryFiveRadiusTwoUpperSource,
  smallExplicitTernarySixRadiusTwoUpperSource,
  smallExplicitTernaryFiveRadiusThreeUpperSource,
  smallExplicitTernarySixRadiusThreeUpperSource,
  smallExplicitQuaternary331UpperSource,
  smallExplicitQuaternary441UpperSource,
  smallExplicitQuaternary442UpperSource,
  smallExplicitQuinary531UpperSource,
  smallExplicitSenary631UpperSource,
  Senary673LRAT.lratSenary673UpperSource,
  Senary683LRAT.upperSource,
  Senary684LRAT.upperSource,
  Senary694LRAT.upperSource,
  Senary695LRAT.upperSource,
  Senary1064LRAT.upperSource,
  smallExplicitSeptenary731UpperSource,
  Septenary784LRAT.upperSource,
  Septenary795LRAT.upperSource,
  smallExplicitOctonary831UpperSource,
  octonaryFourRadiusTwoUpperSource,
  Octonary664LRAT.upperSource,
  Octonary884LRAT.upperSource,
  Octonary885LRAT.upperSource,
  Octonary1085LRAT.upperSource,
  Octonary8106LRAT.upperSource,
  smallExplicitNonary931UpperSource,
  Nonary995LRAT.upperSource,
  Nonary1095LRAT.upperSource,
  smallExplicitDenary1031UpperSource,
  Denary10106LRAT.upperSource,
  smallExplicitElevenary1131UpperSource,
  smallExplicitDuodenary1231UpperSource,
  Duodenary664LRAT.upperSource,
  smallExplicitThirteenary1331UpperSource,
  Tridenary664LRAT.upperSource,
  smallExplicitFourteenary1431UpperSource,
  Quattuordenary664LRAT.upperSource,
  smallExplicitFifteenary1531UpperSource,
  Quindenary664LRAT.upperSource,
  smallExplicitHexadecimal1631UpperSource,
  smallExplicitSeventeenary1731UpperSource,
  smallExplicitEighteenary1831UpperSource,
  quaternaryHammingFiveUpperSource,
  quaternaryFiveRadiusTwoUpperSource,
  binaryHammingUpperSource,
  extensionFieldHammingUpperSource,
  ternaryGolayUpperSource,
  hammingPerfectUpperSource,
  twoBlockCyclic331UpperSource,
  vanLaarhoven6UpperSource,
  vanLaarhoven7UpperSource,
  vanLaarhoven8UpperSource,
  K_8_10_4UpperSource,
  knownBoundQ2N24R4UpperSource,
  knownBoundQ2N26R6UpperSource,
  knownBoundQ2N26R8UpperSource,
  knownBoundQ2N28R5UpperSource,
  knownBoundQ2N28R9UpperSource,
  knownBoundQ2N30R6UpperSource,
  knownBoundQ2N32R7UpperSource,
  knownBoundQ2N33R7UpperSource,
  knownBoundQ4N11R4UpperSource,
  knownBoundQ6N7R2UpperSource,
  knownBoundQ6N8R2UpperSource,
  knownBoundQ7N7R2UpperSource,
  knownBoundQ7N8R4UpperSource,
  knownBoundQ7N9R3UpperSource,
  knownBoundQ9N8R2UpperSource,
  knownBoundQ9N8R4UpperSource,
  knownBoundQ9N9R3UpperSource,
  knownBoundQ9N9R5UpperSource,
  knownBoundQ10N6R1UpperSource,
  knownBoundQ10N8R4UpperSource,
  knownBoundQ12N8R5UpperSource,
  knownBoundQ16N6R2UpperSource
]

def primitiveUpperSource : UpperBoundSource :=
  primitiveUpperSources.foldl (·.min ·) trivialUpperSource

def primitiveUpper (q n r : Nat) : Nat :=
  primitiveUpperSource.value q n r

theorem primitiveUpper_valid (q n r : Nat) :
    QaryKUpper q n r (primitiveUpper q n r) :=
  primitiveUpperSource.valid q n r

def primitiveUpperName (q n r : Nat) : String :=
  primitiveUpperSource.name q n r

end Database
end CoveringCodes
