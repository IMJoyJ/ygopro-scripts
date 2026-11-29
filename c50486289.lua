--アマゾネスの戦士長
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上的怪兽不存在的场合或者只有「亚马逊」怪兽的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从卡组选1张「亚马逊」魔法·陷阱卡或者「融合」在自己场上盖放。这个回合，自己不用「亚马逊」怪兽不能攻击。
local s,id,o=GetID()
-- 注册这张卡的①手卡特殊召唤效果以及②召唤·特殊召唤成功时从卡组盖放魔法·陷阱卡的效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上的怪兽不存在的场合或者只有「亚马逊」怪兽的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合才能发动。从卡组选1张「亚马逊」魔法·陷阱卡或者「融合」在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.sstg)
	e2:SetOperation(s.ssop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 过滤函数：检查怪兽是否为里侧表示或非「亚马逊」(0x4)怪兽
function s.cfilter(c)
	return c:IsFacedown() or not c:IsSetCard(0x4)
end
-- ①效果的发动条件检查：自己场上不存在里侧表示或非「亚马逊」的怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否不存在非表侧「亚马逊」怪兽的卡片
	return not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的目标检查：确认自己怪兽区有空位且这张卡可以通常特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次效果操作信息为特殊召唤这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：若这张卡仍与当前效果有联系，则以表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡仍与效果有联系，则将其以表侧表示特殊召唤到自己场上
	if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
-- 过滤函数：筛选可盖放的「亚马逊」(0x4)魔法·陷阱卡或「融合」(24094653)
function s.filter(c)
	return c:IsSSetable() and (c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSetCard(0x4) or c:IsCode(24094653))
end
-- ②效果的目标检查：确认自己卡组存在可盖放的目标魔法·陷阱卡
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可盖放的「亚马逊」魔陷或「融合」
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
end
-- ②效果的处理函数：施加本回合非「亚马逊」怪兽不能攻击的限制，并从卡组选1张目标卡盖放到自己场上
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	-- 从卡组选1张「亚马逊」魔法·陷阱卡或者「融合」在自己场上盖放。这个回合，自己不用「亚马逊」怪兽不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册持续至回合结束的攻击限制效果
	Duel.RegisterEffect(e1,tp)
	-- 向玩家tp发送选择要盖放卡片的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家tp从卡组选择1张可盖放的「亚马逊」魔法·陷阱卡或「融合」
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	-- 若成功选卡，则将其盖放到自己场上
	if #g>0 then Duel.SSet(tp,g) end
end
-- 攻击限制效果的目标过滤函数：返回非「亚马逊」(0x4)怪兽（禁止其攻击）
function s.atktg(e,c)
	return not c:IsSetCard(0x4)
end
