use amml_api::{ActorUniqueId, FaceProvider, FaceRead, FaceRevision, PlayerFaces};

// the faces of another mod: it has none
pub struct OtherFaces;

impl FaceProvider for OtherFaces {
    fn face(_: ActorUniqueId, _: Option<FaceRevision>, _: &mut [u8; PlayerFaces::BYTES]) -> FaceRead {
        FaceRead::NoFace
    }
}
