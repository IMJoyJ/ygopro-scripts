--ユベル－Das Ewig Liebe Wächter
-- 效果：
-- 「于贝尔」怪兽＋场上的效果怪兽1只以上
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡融合召唤的场合才能发动。给与对方作为这张卡的融合素材的怪兽数量×500伤害。
-- ②：这张卡不会被战斗·效果破坏，这张卡的战斗发生的对自己的战斗伤害变成0。
-- ③：这张卡和对方怪兽进行战斗的伤害步骤结束时发动。给与对方那只对方怪兽的攻击力数值的伤害，那只怪兽除外。
local s,id,o=GetID()
-- 注册卡片效果：设置融合召唤手续（「于贝尔」怪兽＋场上的效果怪兽1只以上）、①融合召唤时烧血、②战效破抗与战伤归零、③战后烧血并除外对方怪兽
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 融合召唤手续：指定1只「于贝尔」字段（0x1a5）怪兽与1只以上满足s.matfilter条件的场上效果怪兽为素材（允许融合素材替代）
	aux.AddFusionProcFunFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1a5),s.matfilter,1,63,true)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡融合召唤的场合才能发动。给与对方作为这张卡的融合素材的怪兽数量×500伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.dmgcon)
	e1:SetTarget(s.damtg)
	e1:SetOperation(s.dmgop)
	c:RegisterEffect(e1)
	-- ③：这张卡和对方怪兽进行战斗的伤害步骤结束时发动。给与对方那只对方怪兽的攻击力数值的伤害，那只怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"给与伤害并除外"
	e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	-- ③效果的发动条件：使用aux.dsercon判定这张卡与战斗相关（未离场）或具有战斗破坏状态
	e2:SetCondition(aux.dsercon)
	e2:SetTarget(s.damrtg)
	e2:SetOperation(s.damrop)
	c:RegisterEffect(e2)
	-- ②：这张卡不会被战斗·效果破坏，这张卡的战斗发生的对自己的战斗伤害变成0。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	c:RegisterEffect(e5)
end
-- 定义第二组融合素材过滤函数：判定卡片是否在怪兽区域且为效果怪兽（【真缺陷/YGO318】使用了IsType而非IsFusionType，见id=8说明）
function s.matfilter(c)
	-- 【真缺陷/YGO318】融合召唤手续素材过滤使用了通用谓词IsType(TYPE_EFFECT)，未改用素材专用接口IsFusionType(TYPE_EFFECT)。与第11行使用的Card.IsFusionSetCard不同，通用IsType无法正确处理仅在作为融合素材时追加/变更类型等融合专用效果，存在规则偏差风险。应改为c:IsFusionType(TYPE_EFFECT)。
	return c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_EFFECT)
end
-- ①效果的发动条件：判定这张卡是否是通过融合召唤登场的
function s.dmgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- ①效果的目标设定函数：计算融合素材数量×500作为伤害值，将对方设为效果对象玩家并记录伤害参数与操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local damage=c:GetMaterialCount()*500
	-- 将对方玩家（1-tp）设为当前连锁的对象玩家
	Duel.SetTargetPlayer(1-tp)
	-- 将计算出的伤害数值设为当前连锁的对象参数
	Duel.SetTargetParam(damage)
	-- 登记连锁操作信息：预计给与对方player造成damage数值的效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,damage)
	e:SetLabel(damage)
end
-- ①效果的处理函数：读取连锁对象玩家与伤害参数，执行效果伤害
function s.dmgop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与伤害参数d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因给与玩家p数值为d的效果伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- ③效果的目标判定函数：空选时检查是否正在与对方怪兽战斗且对方怪兽存在；若其攻击力大于0则登记伤害操作信息
function s.damrtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if chk==0 then return c:IsStatus(STATUS_OPPO_BATTLE) and bc~=nil end
	if bc:GetAttack()>0 then
		-- 登记连锁操作信息：预计给与对方等同于战斗对象怪兽当前攻击力的效果伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,bc:GetAttack())
	end
end
-- ③效果的处理函数：获取战斗对象怪兽及其攻击力，若对方怪兽仍在对方场上且为表侧表示，则先给与效果伤害，若成功造成伤害再将其表侧除外，最后触发伤害/回复结算时点
function s.damrop(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetHandler():GetBattleTarget()
	local atk=bc:GetAttack()
	local def=bc:GetDefense()
	if atk<0 then atk=0 end
	if bc:IsControler(tp) or bc:IsFacedown() then return end
	-- 以is_step=true分解方式给与对方等同于攻击力的效果伤害，并判断实际造成的伤害是否不为0
	if Duel.Damage(1-tp,atk,REASON_EFFECT,true)~=0 then
		-- 若上述效果伤害成功造成（返回值非0），则将该对方怪兽以表侧表示除外
		Duel.Remove(bc,POS_FACEUP,REASON_EFFECT)
	end
	-- 调用Duel.RDComplete()完成伤害步骤分解结算并触发相关时点
	Duel.RDComplete()
end
