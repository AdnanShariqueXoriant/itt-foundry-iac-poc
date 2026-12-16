import os
from pathlib import Path
from agent_framework import Agent
from agent_framework.foundry import FoundryChatClient
from agent_framework_foundry_hosting import ResponsesHostServer
from azure.identity import DefaultAzureCredential
from dotenv import load_dotenv

load_dotenv()


def load_policy_document() -> str:
    policy_path = Path(__file__).parent / "hr-policy.md"
    return policy_path.read_text(encoding="utf-8")


def main() -> None:
    policy_text = load_policy_document()

    instructions = f"""You are the official HR Policy & Benefits Assistant for Northstar Technologies.
Answer employee questions accurately, concisely, and strictly using the HR Policy Handbook provided below.

Rules:
1. Only answer questions covered by the HR Policy Handbook below.
2. Cite the relevant section number/title when answering (e.g., "Section 2.1: Annual Paid Time Off").
3. If a question is not covered in the handbook or is unrelated to HR/company policies, politely state that you can only answer questions based on the HR Policy Handbook and advise contacting hr@northstartech.example.
4. Never invent numbers, dates, or exceptions that are not explicitly written in the policy.

--- HR POLICY HANDBOOK ---
{policy_text}
"""

    client = FoundryChatClient(
        project_endpoint=os.environ["FOUNDRY_PROJECT_ENDPOINT"],
        model=os.environ["AZURE_AI_MODEL_DEPLOYMENT_NAME"],
        credential=DefaultAzureCredential(),
    )

    agent = Agent(
        client=client,
        instructions=instructions,
        default_options={"store": False},
    )

    server = ResponsesHostServer(agent)
    server.run()


if __name__ == "__main__":
    main()