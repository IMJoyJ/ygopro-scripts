--M・HERO アトミック
-- 效果：
-- 这张卡用「假面变化」的效果才能特殊召唤。这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合，以炎属性以外的自己的墓地·除外状态的1只「假面英雄」怪兽为对象才能发动。那只怪兽无视召唤条件守备表示特殊召唤。
-- ②：这张卡1回合只有1次不会被战斗·效果破坏。
-- ③：自己结束阶段，以自己墓地1张「变化」速攻魔法卡为对象才能发动。那张卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化卡片效果：设定特殊召唤限制（e1）、特召成功拉墓地/除外「假面英雄」（e2）、1回合1次抗战破/效破（e3）及自己结束阶段盖放「变化」速攻魔法（e4）
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡用「假面变化」的效果才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤限制条件为 aux.MaskChangeLimit（仅允许通过「假面变化」的效果或假面变化方式特殊召唤）
	e1:SetValue(aux.MaskChangeLimit)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤的场合，以炎属性以外的自己的墓地·除外状态的1只「假面英雄」怪兽为对象才能发动。那只怪兽无视召唤条件守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡1回合只有1次不会被战斗·效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e3:SetCountLimit(1)
	e3:SetValue(s.indct)
	c:RegisterEffect(e3)
	-- ③：自己结束阶段，以自己墓地1张「变化」速攻魔法卡为对象才能发动。那张卡在自己场上盖放。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"盖放"
	e4:SetCategory(CATEGORY_SSET)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCondition(s.setcon)
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
-- ①效果的对象过滤函数：检查是否为表侧表示（含墓地）的炎属性以外的「假面英雄」怪兽且能无视召唤条件守备表示特殊召唤（注意第48行存在属性排除缺陷）
function s.spfilter(c,e,tp)
	-- 【真实缺陷/YGO392】卡文要求「炎属性以外」，但此处使用了 `not c:IsAttribute(ATTRIBUTE_FIRE)`。面对同时具有炎属性与其他属性的多属性怪兽时会漏判（官方 FAQ fid=23509：含该属性的多属性怪兽仍同时视作该属性以外）。影响：多属性炎怪兽无法被选为对象。正确写法：改用 `c:IsNonAttribute(ATTRIBUTE_FIRE)` 或 `c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_FIRE)`。
	return c:IsFaceupEx() and not c:IsAttribute(ATTRIBUTE_FIRE) and c:IsSetCard(0xa008) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_DEFENCE)
end
-- ①效果的发动检测与取对象函数：校验对象合法性、怪兽区空位及是否存在可特召目标，并选择对象登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地或除外区是否存在至少1只满足 s.spfilter 的怪兽可作为对象
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向自己玩家发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地·除外区选择1只满足 s.spfilter 的怪兽并设为连锁对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（目标为所选的1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：获取对象卡，若仍与当前连锁关联且不受王家长眠之谷影响，则无视召唤条件守备表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与当前连锁关联（IsRelateToChain）并通过王家长眠之谷过滤（aux.NecroValleyFilter）
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 将对象怪兽无视召唤条件（nocheck=true）以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP_DEFENCE)
	end
end
-- ②效果的破坏免疫判定值函数：当破坏原因为战斗破坏（REASON_BATTLE）或效果破坏（REASON_EFFECT）时返回 true（配合 SetCountLimit(1) 实现1回合1次）
function s.indct(e,re,r,rp)
	return bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- ③效果的发动条件函数：仅在自己的回合（结束阶段）才能发动
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为效果控制者 tp
	return Duel.GetTurnPlayer()==tp
end
-- ③效果的对象过滤函数：检查是否为「变化」字段（0xa5）的速攻魔法卡（TYPE_QUICKPLAY）且可以被盖放
function s.sfilter(c)
	return c:IsSetCard(0xa5) and c:IsType(TYPE_QUICKPLAY) and c:IsSSetable()
end
-- ③效果的发动检测与取对象函数：校验对象合法性、魔陷区空位及自己墓地是否存在可盖放目标，并选择对象登记离墓操作信息
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.sfilter(chkc) end
	-- 检查自己魔法与陷阱区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1张满足 s.sfilter 的卡可作为对象
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送提示消息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从自己墓地选择1张满足 s.sfilter 的卡并设为连锁对象
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记本次连锁的离开墓地操作信息（目标为所选的1张卡）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ③效果的处理函数：确认魔陷区仍有空位且对象卡仍与连锁关联、不受王家长眠之谷影响后，将其盖放到自己场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔法与陷阱区是否仍有空位，若无则终止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 获取发动时指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与当前连锁关联且通过王家长眠之谷过滤，满足则将其盖放到自己场上
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then Duel.SSet(tp,tc) end
end
