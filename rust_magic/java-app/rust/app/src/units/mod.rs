use axum::{
    Json, Router,
    body::Bytes,
    http::StatusCode,
    response::IntoResponse,
    routing::{get, post},
};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};

#[derive(Serialize)]
struct HealthResponse {
    status: &'static str,
    service: &'static str,
}

#[derive(Serialize)]
struct Item {
    id: i32,
    name: &'static str,
    category: &'static str,
    price: f64,
}

#[derive(Deserialize, Default)]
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

const ITEMS: &[Item] = &[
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

async fn health() -> Json<HealthResponse> {
    Json(HealthResponse {
        status: "ok",
        service: "rust-magic",
    })
}

async fn get_items() -> Json<&'static [Item]> {
    Json(ITEMS)
}

async fn compute(body: Bytes) -> impl IntoResponse {
    let req: ComputeRequest = if body.is_empty() {
        ComputeRequest::default()
    } else {
        match serde_json::from_slice(&body) {
            Ok(parsed) => parsed,
            Err(_) => return StatusCode::BAD_REQUEST.into_response(),
        }
    };

    let input = req
        .input
        .unwrap_or_else(|| "rust-magic-demo".to_string());
    let rounds = req.rounds.unwrap_or(500).clamp(1, 5000);
    let input_length = input.chars().count();

    let mut hash = input.into_bytes();
    for _ in 0..rounds {
        let mut hasher = Sha256::new();
        hasher.update(&hash);
        hash = hasher.finalize().to_vec();
    }

    Json(ComputeResponse {
        digest: hex::encode(hash),
        rounds,
        input_length,
    })
    .into_response()
}

pub fn router() -> Router {
    Router::new()
        .route("/health", get(health))
        .route("/api/items", get(get_items))
        .route("/api/compute", post(compute))
}
