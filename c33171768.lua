--サイキッカー・オラクル
-- 效果：
-- 念动力族怪兽＋同调·超量·连接怪兽
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：这张卡融合召唤时适用。这张卡的攻击力直到下个回合的结束时上升那些作为融合素材的同调·超量·连接怪兽数量×1000。
-- ②：对方把怪兽特殊召唤之际才能发动。那个无效，那些怪兽除外。
-- ③：融合召唤的这张卡被送去墓地的场合，从自己墓地把1张「瞬间移动」通常·速攻魔法卡除外才能发动。这张卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册融合素材手续（【注意真实缺陷】缺少 `c:EnableReviveLimit()`，详见第10行注释）、①素材检查加攻、②无效特殊召唤并除外、③送墓自苏生。
function s.initial_effect(c)
	-- 【真实脚本缺陷 / YGO260】为融合怪兽注册召唤手续（念动力族怪兽＋同调·超量·连接怪兽，允许融合替代/简易融合等insf=true），但本卡缺少 `c:EnableReviveLimit()`！经核查 ocgcore/card.cpp:3507（`is_affected_by_effect(EFFECT_REVIVE_LIMIT) && !is_status(STATUS_PROC_COMPLETE)`）及 procedure.lua，aux.AddFusionProcFun2 不会自动添加苏生限制，导致本卡若未经正规融合召唤直接从额外卡组送去墓地/除外区时，仍可被死者苏生等效果直接苏生，违反融合怪兽苏生限制规则；正确写法应在 `s.initial_effect(c)` 开头补上 `c:EnableReviveLimit()`。
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsRace,RACE_PSYCHO),aux.FilterBoolFunction(Card.IsFusionType,TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK),true)
	-- ①：这张卡融合召唤时适用。（通过素材检查效果 EFFECT_MATERIAL_CHECK 在融合召唤时记录并赋予攻击力上升效果。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_MATERIAL_CHECK)
	e1:SetValue(s.matcheck)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽特殊召唤之际才能发动。那个无效，那些怪兽除外。（这个卡名的②的效果1回合只能使用1次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤无效"
	e2:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_SPSUMMON)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- ③：融合召唤的这张卡被送去墓地的场合，从自己墓地把1张「瞬间移动」通常·速攻魔法卡除外才能发动。这张卡特殊召唤。（这个卡名的③的效果1回合只能使用1次。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
s.material_type=TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK
-- 素材过滤函数：判定融合素材是否属于同调·超量·连接怪兽（IsFusionType）。
function s.matfilter(c)
	return c:IsFusionType(TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
end
-- 素材检查回调函数：统计本次融合素材中同调·超量·连接怪兽的数量，给自身附加攻击力上升（数量×1000）且持续至下个回合结束时的单卡效果（带客户端提示）。
function s.matcheck(e,c)
	local g=c:GetMaterial():Filter(s.matfilter,nil)
	local atk=g:GetCount()
	-- 这张卡的攻击力直到下个回合的结束时上升那些作为融合素材的同调·超量·连接怪兽数量×1000。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))  --"「念动力体先知」效果适用中"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e1:SetValue(atk*1000)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_DISABLE+RESET_PHASE+PHASE_END,2)
	c:RegisterEffect(e1)
end
-- ②效果发动条件：对方进行不入连锁的特殊召唤之际（tp~=ep 且当前连锁数==0）才能发动。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认是对方（tp~=ep）的特殊召唤，且当前不处于连锁处理中（Duel.GetCurrentChain()==0，即特召之际时点）。
	return tp~=ep and Duel.GetCurrentChain()==0
end
-- ②效果发动检查与操作信息：检查发动方是否被允许执行除外，并登记无效特殊召唤与除外的操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己未被禁止除外卡片（Duel.IsPlayerCanRemove(tp)）。
	if chk==0 then return Duel.IsPlayerCanRemove(tp) end
	-- 设置操作信息：预计使正在特殊召唤的怪兽组 eg 全部特殊召唤无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
	-- 设置操作信息：预计将正在特殊召唤的怪兽组 eg 全部除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,eg:GetCount(),0,0)
end
-- ②效果处理函数：使对方的特殊召唤无效，并将那些怪兽表侧除外。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使事件卡组 eg 中所有怪兽的特殊召唤无效。
	Duel.NegateSummon(eg)
	-- 将事件卡组 eg 中被无效的怪兽以效果原因表侧除外。
	Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
end
-- ③效果发动条件：这张卡是从怪兽区送去墓地（IsPreviousLocation(LOCATION_MZONE)），且此前是通过融合召唤出场的（IsSummonType(SUMMON_TYPE_FUSION)）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_FUSION)
end
-- 代价过滤函数：筛选自己墓地中卡名含「瞬间移动」（0x1cc）的通常魔法（GetType()==TYPE_SPELL）或速攻魔法（IsType(TYPE_QUICKPLAY)）且能作为代价除外的卡。
function s.cfilter(c)
	return (c:GetType()==TYPE_SPELL or c:IsType(TYPE_QUICKPLAY)) and c:IsSetCard(0x1cc) and c:IsAbleToRemoveAsCost()
end
-- ③效果代价函数：从自己墓地选择1张符合条件的「瞬间移动」通常·速攻魔法卡（排除自身）并表侧除外。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：确认自己墓地存在至少1张符合 cfilter 条件的卡（排除自身）。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向发动方提示选择要除外的卡片。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动方从自己墓地选择1张符合条件的卡。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 将选中的卡片以代价原因（REASON_COST）表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ③效果发动检查与操作信息：检查自己怪兽区是否有空位且自身能被特殊召唤，并登记自身特召的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将自身（e:GetHandler()）1只特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ③效果处理函数：若自身仍与当前连锁保持联系且不受王家长眠之谷阻挡，则将其表侧特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理前检查自身是否仍在原位置与连锁保持联系（IsRelateToChain）且可通过王家长眠之谷检查（aux.NecroValleyFilter）。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将自身以表侧表示（POS_FACEUP）特殊召唤到自己场上（不无视召唤条件与苏生限制）。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
