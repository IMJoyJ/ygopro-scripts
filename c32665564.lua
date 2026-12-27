--零王の契約書
-- 效果：
-- 这个卡名在规则上也当作「DD」卡使用。这个卡名的①的效果1回合只能使用1次。
-- ①：以「零王的契约书」以外的自己场上1张「DD」卡为对象才能发动。那张卡破坏，从卡组把1只「DD」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是「DD」怪兽不能特殊召唤。
-- ②：自己准备阶段发动。自己受到1000伤害。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续魔法卡发动空效果e1，以及①效果e2（炸己方DD卡并从卡组特召DD怪兽）与②效果e3（自己准备阶段自伤1000）
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：以「零王的契约书」以外的自己场上1张「DD」卡为对象才能发动。那张卡破坏，从卡组把1只「DD」怪兽特殊召唤。（这个卡名的①的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ②：自己准备阶段发动。自己受到1000伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"伤害效果"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.damcon)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
end
-- 筛选可被破坏且破坏后自己仍有怪兽区空位的表侧「DD」卡（排除「零王的契约书」自身）
function s.desfilter(c,tp)
	-- 判断卡片不是「零王的契约书」自身、表侧表示、属于「DD」字段（0xaf），且该卡离场后自己怪兽区至少有1个空位
	return not c:IsCode(id) and c:IsFaceup() and c:IsSetCard(0xaf) and Duel.GetMZoneCount(tp,c)>0
end
-- 筛选卡组中可以通常特殊召唤的「DD」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xaf) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标校验与选择函数（脚本缺陷/YGO304：if chkc分支缺少chkc:IsOnField()位置限定，见id=8）
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验`if chkc then`仅检查了chkc:IsControler(tp)和s.desfilter(chkc,tp)，但s.desfilter未限定IsOnField()/IsLocation(LOCATION_ONFIELD)，与同函数Duel.IsExistingTarget限定的LOCATION_ONFIELD不一致；当暗迁士等转移对象的效果适用时，可能非法将对象转移至自己其他区域的表侧表示「DD」卡（如表侧表示的除外区或额外卡组灵摆怪兽，且只要自己怪兽区本有空位Duel.GetMZoneCount(tp,c)>0即可通过）；正确写法应补充chkc:IsOnField()
	if chkc then return chkc:IsControler(tp) and s.desfilter(chkc,tp) end
	-- 检查自己场上（LOCATION_ONFIELD）是否存在至少1张满足desfilter的可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_ONFIELD,0,1,nil,tp)
		-- 同时检查自己卡组中是否存在至少1只可特殊召唤的「DD」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 向自己弹出提示「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在自己场上选择1张满足desfilter的「DD」卡作为效果对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 设置操作信息：预计破坏选中的1张对象卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：预计从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：破坏对象卡后若自己怪兽区有空位则从卡组特召1只「DD」怪兽，并在本回合结束后限制自己只能特召「DD」怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡tc
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍在场上并与当前连锁关联（IsRelateToChain）、以效果成功破坏该卡，且自己主要怪兽区仍有空位
	if tc:IsRelateToChain() and Duel.Destroy(tc,REASON_EFFECT)~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己弹出提示「请选择要特殊召唤的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只满足spfilter的「DD」怪兽
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的「DD」怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是「DD」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己玩家tp注册持续到回合结束时的特殊召唤限制誓约效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制条件：禁止特殊召唤不属于「DD」字段（0xaf）的怪兽
function s.splimit(e,c)
	return not c:IsSetCard(0xaf)
end
-- ②效果的发动条件函数：仅在自己的准备阶段触发
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为自己tp
	return Duel.GetTurnPlayer()==tp
end
-- ②效果的目标函数：必发效果，将对象玩家设置为自己tp并登记1000点效果伤害信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1000（表示伤害数值）
	Duel.SetTargetParam(1000)
	-- 设置操作信息：预计给自己造成1000点伤害（CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,0,0,tp,1000)
end
-- ②效果的处理函数：对对象玩家造成对象参数数值的效果伤害
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与对象参数d（1000点伤害）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果（REASON_EFFECT）给玩家p造成d点（1000点）伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
