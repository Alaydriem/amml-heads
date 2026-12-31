use super::FaceImage;

/// A change to the set of known player faces, sent from the packet side to the render side.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum FaceUpdate {
    Add { uuid: [u8; 16], actor: i64, face: Box<FaceImage> },
    Skin { uuid: [u8; 16], face: Box<FaceImage> },
    // a player in the list whose skin has no readable face
    Faceless { uuid: [u8; 16], actor: i64 },
    // a new skin with no readable face
    SkinUnreadable { uuid: [u8; 16] },
    Remove { uuid: [u8; 16] },
    Clear,
}
