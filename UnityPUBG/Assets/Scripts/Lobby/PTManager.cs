using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace UnityPUBG.Scripts.Lobby
{
    public class PTManager : Photon.PunBehaviour
    {
        public static PTManager Instance;

        /// <summary>
        /// 시작 대기 시간
        /// </summary>
        [SerializeField]
        private int waitTime = 10;

        private Coroutine gameStartCoroutine;
        private bool isLoadingGame;
        private UnityEngine.UI.Text countDownText;

        #region 유니티 메시지
        private void Start()
        {
            Instance = this;
            PhotonNetwork.autoCleanUpPlayerObjects = false;
        }
        #endregion

        #region Photon Messages
        public override void OnLeftRoom()
        {
            SceneManager.LoadScene("MainMenu");
        }

        public override void OnPhotonPlayerConnected(PhotonPlayer newPlayer)
        {
            //base.OnPhotonPlayerConnected(newPlayer);

            Debug.Log("OnPhotonPlayerConnected() " + newPlayer.NickName);

            if (PhotonNetwork.isMasterClient)
            {
                Debug.Log("OnPhotonPlayerConnected isMasterClient " + PhotonNetwork.isMasterClient);

                if (IsRoomFull())
                    StartGame();
                else
                    Debug.Log("PlayerCount : " + PhotonNetwork.playerList.Length);
            }
        }

        public override void OnPhotonPlayerDisconnected(PhotonPlayer otherPlayer)
        {
            //base.OnPhotonPlayerDisconnected(otherPlayer);

            Debug.Log("OnPhotonPlayerDisconnected() " + otherPlayer.NickName);

            if (PhotonNetwork.isMasterClient)
            {
                Debug.Log("OnPhotonPlayerConnected isMasterClient" + PhotonNetwork.isMasterClient);

                if (gameStartCoroutine != null && !IsRoomFull())
                {
                    StopCoroutine(gameStartCoroutine);
                    gameStartCoroutine = null;
                    if (countDownText != null)
                        countDownText.text = "플레이어 대기 중...";
                }
            }
        }
        #endregion

        /// <summary>
        /// 게임 룸을 로딩하는 함수
        /// </summary>
        public void StartGame()
        {
            if (!PhotonNetwork.isMasterClient || !IsRoomFull() || gameStartCoroutine != null || isLoadingGame)
                return;

            gameStartCoroutine = StartCoroutine(GameStart());
        }

        private bool IsRoomFull()
        {
            return MainMenu.Launcher.Instance != null &&
                   PhotonNetwork.playerList.Length >= MainMenu.Launcher.Instance.MaxPlayersPerRoom;
        }

        private void LoadGameRoom()
        {
            if (!PhotonNetwork.isMasterClient)
            {
                Debug.LogError("PhotonNetwork : Trying to Load a level but we are not the master Client");
                return;
            }

            Debug.Log("PhotonNetwork : Loading Level : " + PhotonNetwork.room.PlayerCount);
            //PhotonNetwork.LoadLevel("GameWorld");
            PhotonNetwork.LoadLevel("Sandbox");
        }

        #region 코루틴
        private IEnumerator GameStart()
        {
            GameObject countDownObject = GameObject.Find("StartCountDown");
            countDownText = countDownObject != null ? countDownObject.GetComponent<UnityEngine.UI.Text>() : null;

            for (int i = 0; i < waitTime; i++)
            {
                if (!PhotonNetwork.isMasterClient || !IsRoomFull())
                {
                    if (countDownText != null)
                        countDownText.text = "플레이어 대기 중...";
                    gameStartCoroutine = null;
                    yield break;
                }

                if (countDownText != null)
                    countDownText.text = "게임 시작까지 : " + (waitTime - i).ToString() + "초";

                yield return new WaitForSeconds(1f);
            }

            if (PhotonNetwork.isMasterClient && IsRoomFull())
            {
                isLoadingGame = true;
                LoadGameRoom();
            }

            gameStartCoroutine = null;
            yield break;
        }
        #endregion
    }
}
