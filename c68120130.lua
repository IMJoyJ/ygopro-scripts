--ジャンク・ディフェンダー
-- 效果：
-- 对方怪兽的直接攻击宣言时，这张卡可以从手卡特殊召唤。此外，1回合1次，可以把这张卡的守备力直到结束阶段时上升300。这个效果在对方回合也能发动。
function c68120130.initial_effect(c)
	-- 对方怪兽的直接攻击宣言时，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(68120130,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c68120130.spcon)
	e1:SetTarget(c68120130.sptg)
	e1:SetOperation(c68120130.spop)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，可以把这张卡的守备力直到结束阶段时上升300。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(68120130,1))  --"守备上升"
	e2:SetCategory(CATEGORY_DEFCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCountLimit(1)
	-- 设置发动条件为 aux.dscon：若当前处于伤害步骤，则限制只能在伤害计算前发动
	e2:SetCondition(aux.dscon)
	e2:SetOperation(c68120130.defup)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：获取当前攻击宣言的怪兽，判断是否为对方怪兽且处于直接攻击状态
function c68120130.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗正在攻击宣言的怪兽卡对象 at
	local at=Duel.GetAttacker()
	-- 确认攻击怪兽的控制者为对方（1-tp），并且没有攻击对象怪兽（即直接攻击）
	return at:IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- ①效果的发动对象函数（前半）：检查自己怪兽区有空位且手卡中的这张卡可以被效果特殊召唤
function c68120130.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 若为发动可行性检查（chk==0），要求自己怪兽区可用空格数大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向对方玩家展示手卡中的这张卡以确认发动条件合法
	Duel.ConfirmCards(1-tp,c)
	-- 确认后手动洗切自己的手卡（同时重置手卡状态检测）
	Duel.ShuffleHand(tp)
	-- 登记操作信息：预计从手卡特殊召唤自身 1 只（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：确认这张卡仍与效果保持联系后，将其从手卡以表侧表示特殊召唤到自己场上
function c68120130.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以通常效果特殊召唤方式（sumtype=0）表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ②效果的处理函数：为自身注册一个单一永续效果，使其守备力直到结束阶段（回合结束）上升300
function c68120130.defup(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 把这张卡的守备力直到结束阶段时上升300。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_DEFENSE)
	e1:SetValue(300)
	-- [真实裁定缺陷/YGO401] 此处为怪兽自身二速发动、仅作用于自身的守备力上升效果，但 SetReset 缺少 RESET_DISABLE；按官方 OCG FAQ 18191，仅作用于自身的攻守变化效果在怪兽被效果遮蒙者/无限泡影等无效化时应当消失且不再恢复。经核查 ocgcore（field.cpp:2066、card.cpp:1750、effect.cpp:635），缺乏 RESET_DISABLE 会导致临时无效期间被压制、无效解除后守备力错误回弹 +300；应补充 +RESET_DISABLE。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
