use std::sync::{Arc, Mutex, PoisonError};

use amml_api::{ActorUniqueId, FaceProvider, FaceRead, FaceRevision, PlayerFaces};

use crate::services::HeadsRuntime;

// the runtime of the enabled mod, for the reads of other mods. The lock is held only to take or set the `Arc`
static PROVIDING: Mutex<Option<Arc<HeadsRuntime>>> = Mutex::new(None);

// the `player.faces` table of the mod: any thread of any mod reads it, also after disable, which answers `Off`
pub struct HeadsFaces;

impl HeadsFaces {
    pub fn attach(runtime: Arc<HeadsRuntime>) {
        *PROVIDING.lock().unwrap_or_else(PoisonError::into_inner) = Some(runtime);
    }

    pub fn detach() {
        let runtime = PROVIDING.lock().unwrap_or_else(PoisonError::into_inner).take();
        drop(runtime);
    }
}

impl FaceProvider for HeadsFaces {
    fn face(actor: ActorUniqueId, known: Option<FaceRevision>, out: &mut [u8; PlayerFaces::BYTES]) -> FaceRead {
        // the guard is dropped here, so the face lock is never taken under it
        let runtime = PROVIDING.lock().unwrap_or_else(PoisonError::into_inner).clone();
        runtime.map_or(FaceRead::Off, |runtime| runtime.face(actor.0, known, out))
    }
}
