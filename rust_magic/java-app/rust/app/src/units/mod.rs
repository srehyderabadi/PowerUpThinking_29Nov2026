use axum::{
    Json, Router,
    body::Bytes,
    http::{StatusCode, Uri},
    response::IntoResponse,
    routing::{get, post},
};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};

#[derive(Serialize)]
struct Item {
    id: i32,
    name: &'static str,
    category: &'static str,
    price: f64,
}

#[derive(Deserialize)]
struct ComputeRequest {
    input: Option<String>,
    rounds: Option<i32>,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct ComputeResponse {
    digest: String,
    rounds: i32,
    input_length: usize,
}

#[derive(Serialize)]
struct ErrorResponse {
    timestamp: &'static str,
    status: u16,
    error: &'static str,
    path: String,
}

const ITEMS: [Item; 5] = [
    Item {
        id: 1,
        name: "Gateway Proxy",
        category: "networking",
        price: 49.99,
    },
    Item {
        id: 2,
        name: "Trace Collector",
        category: "observability",
        price: 89.5,
    },
    Item {
        id: 3,
        name: "Chaos Injector",
        category: "resilience",
        price: 29.0,
    },
    Item {
        id: 4,
        name: "SLO Evaluator",
        category: "monitoring",
        price: 59.75,
    },
    Item {
        id: 5,
        name: "Policy Enforcer",
        category: "security",
        price: 74.25,
    },
];

async fn health() -> impl IntoResponse {
    Json(serde_json::json!({
        "status": "ok",
        "service": "rust-magic"
    }))
}

async fn get_items() -> impl IntoResponse {
    Json(&ITEMS)
}

async fn compute(body: Bytes) -> impl IntoResponse {
    let req: Option<ComputeRequest> = if body.is_empty() {
        None
    } else {
        serde_json::from_slice(&body).ok()
    };

    let input = req
        .as_ref()
        .and_then(|r| r.input.as_deref())
        .unwrap_or("rust-magic-demo");
    let rounds = req
        .as_ref()
        .and_then(|r| r.rounds)
        .unwrap_or(500)
        .clamp(1, 5000);

    let mut hash = input.as_bytes().to_vec();
    for _ in 0..rounds {
        hash = Sha256::digest(&hash).to_vec();
    }

    Json(ComputeResponse {
        digest: hex::encode(&hash),
        rounds,
        input_length: input.len(),
    })
}

async fn not_found(uri: Uri) -> impl IntoResponse {
    (
        StatusCode::NOT_FOUND,
        Json(ErrorResponse {
            timestamp: "2026-11-28T18:14:00.000+00:00",
            status: 404,
            error: "Not Found",
            path: uri.path().to_string(),
        }),
    )
}

pub fn router() -> Router {
    Router::new()
        .route("/health", get(health))
        .route("/api/items", get(get_items))
        .route("/api/compute", post(compute))
        .fallback(not_found)
}
