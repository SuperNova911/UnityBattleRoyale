using UnityEngine;
using UnityPUBG.Scripts.Entities;
using UnityPUBG.Scripts.Items;
using UnityPUBG.Scripts.Logic;
using UnityPUBG.Scripts.Utilities;

namespace UnityPUBG.Scripts
{
    [RequireComponent(typeof(SphereCollider), typeof(Rigidbody))]
    public class ProjectileBase : PoolObject
    {
        private ProjectileInfo projectileInfo;
        private SphereCollider projectileSphereCollider;
        private Rigidbody projectileRigidbody;
        private Transform firingOwner;
        private bool isInPool;

        public bool isFired { get; private set; }

        private void Awake()
        {
            projectileSphereCollider = GetComponent<SphereCollider>();
            projectileSphereCollider.isTrigger = true;
            projectileRigidbody = GetComponent<Rigidbody>();
            projectileRigidbody.useGravity = false;
        }

        private void FixedUpdate()
        {
            if (isFired)
            {
                projectileRigidbody.MovePosition(transform.position + projectileInfo.fireDirection * projectileInfo.speed * Time.fixedDeltaTime);
            }
        }

        private void OnTriggerEnter(Collider other)
        {
            if (!isFired || isInPool)
            {
                return;
            }

            if (firingOwner != null && other.transform.root == firingOwner.root)
            {
                return;
            }

            var damageableEntity = other.GetComponentInParent<IDamageable>();
            if (damageableEntity == null)
            {
                return;
            }

            damageableEntity.OnTakeDamage(projectileInfo.damage, projectileInfo.damageType);

            Rigidbody targetRigidbody = other.attachedRigidbody;
            if (targetRigidbody == null)
            {
                targetRigidbody = other.GetComponentInParent<Rigidbody>();
            }

            if (targetRigidbody != null && projectileInfo.knockbackPower > 0f)
            {
                targetRigidbody.AddForce(projectileInfo.fireDirection * 500f * projectileInfo.knockbackPower);
            }

            SaveToPool();
        }

        public override void OnObjectReuse()
        {
            CancelInvoke(nameof(SaveToPool));
            isInPool = false;
            isFired = false;
            firingOwner = null;
        }

        public override void OnObjectSaveToPool()
        {
            CancelInvoke(nameof(SaveToPool));
            isFired = false;
            isInPool = true;
            firingOwner = null;
        }

        public void InitializeProjectile(ProjectileInfo projectileInfo, Vector3 startPosition, Transform firingOwner)
        {
            this.projectileInfo = projectileInfo;
            this.firingOwner = firingOwner;
            transform.position = startPosition;
            transform.LookAt(transform.position + projectileInfo.fireDirection);
            projectileSphereCollider.radius = projectileInfo.colliderRadius;
        }

        public void Fire()
        {
            if (isInPool)
            {
                return;
            }

            CancelInvoke(nameof(SaveToPool));
            isFired = true;
            Invoke(nameof(SaveToPool), projectileInfo.lifeTime);
        }

        private void SaveToPool()
        {
            if (isInPool)
            {
                return;
            }

            isInPool = true;
            CancelInvoke(nameof(SaveToPool));
            ObjectPoolManager.Instance.SaveObjectToPool(this);
        }

        public struct ProjectileInfo
        {
            public readonly Vector3 fireDirection;
            public readonly float speed;
            public readonly float lifeTime;
            public readonly float colliderRadius;
            public readonly float damage;
            public readonly DamageType damageType;
            public readonly float knockbackPower;

            public ProjectileInfo(Vector3 fireDirection, float speed, float lifeTime, float colliderRadius, float damage, DamageType damageType, float knockbackPower)
            {
                this.fireDirection = fireDirection;
                this.speed = speed;
                this.lifeTime = lifeTime;
                this.colliderRadius = colliderRadius;
                this.damage = damage;
                this.damageType = damageType;
                this.knockbackPower = knockbackPower;
            }
        }
    }
}
