--御巫舞踊－迷わし鳥
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：装备怪兽不会被效果破坏。
-- ②：自己的「御巫」怪兽进行战斗的伤害步骤结束时，以场上1张卡为对象才能发动。那张卡回到手卡。
-- ③：这张卡在墓地存在的场合，以自己墓地1只「御巫」怪兽为对象才能发动。那只怪兽特殊召唤，把这张卡装备。这个效果特殊召唤的怪兽从场上离开的场合除外。
function c57736667.initial_effect(c)
	-- 装备魔法卡的发动：以场上1只表侧表示怪兽为对象，将这张卡作为装备卡装备给该怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c57736667.target)
	e1:SetOperation(c57736667.activate)
	c:RegisterEffect(e1)
	-- 装备对象限制（不可被无效）：任意表侧表示怪兽均可作为这张卡的装备对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：装备怪兽不会被效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- 这个卡名的②③的效果1回合各能使用1次。②：自己的「御巫」怪兽进行战斗的伤害步骤结束时，以场上1张卡为对象才能发动。那张卡回到手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,57736667)
	e4:SetCondition(c57736667.thcon)
	e4:SetTarget(c57736667.thtg)
	e4:SetOperation(c57736667.thop)
	c:RegisterEffect(e4)
	-- 这个卡名的②③的效果1回合各能使用1次。③：这张卡在墓地存在的场合，以自己墓地1只「御巫」怪兽为对象才能发动。那只怪兽特殊召唤，把这张卡装备。这个效果特殊召唤的怪兽从场上离开的场合除外。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetCountLimit(1,57736668)
	e5:SetTarget(c57736667.sptg)
	e5:SetOperation(c57736667.spop)
	c:RegisterEffect(e5)
end
-- 卡的发动目标函数：校验转移对象（chkc），确认场上存在表侧表示怪兽，让操作者选择1只作为装备对象并设置装备操作信息。
function c57736667.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动条件检查（chk==0）：确认场上是否存在至少1只表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向操作者发送选择提示信息：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让操作者在双方怪兽区域选择1只表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：预计将这张卡自身作为装备卡装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 卡的发动处理函数：若这张卡和对象怪兽均与效果有联系且对象仍为表侧表示，则将这张卡装备给对象怪兽。
function c57736667.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为操作者的装备卡装备给对象怪兽 tc。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ②效果发动条件：确认这张卡目前处于装备状态（有装备怪兽 ec），且我方存在正在进行战斗的「御巫」怪兽。
function c57736667.thcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 获取我方控制的正处于战斗中的怪兽。
	local a=Duel.GetBattleMonster(tp)
	return a and ec and a:IsSetCard(0x18d)
end
-- 过滤函数：检查卡片是否可以返回手卡。
function c57736667.thfilter(c)
	return c:IsAbleToHand()
end
-- ②效果目标函数：校验转移对象（chkc），确认场上存在可回手卡的卡，让操作者选择1张作为对象并设置回手卡操作信息。
function c57736667.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and c57736667.thfilter(chkc) end
	-- 发动条件检查（chk==0）：确认场上是否存在至少1张可返回手卡的卡。
	if chk==0 then return Duel.IsExistingTarget(c57736667.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向操作者发送选择提示信息：请选择要返回手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让操作者在双方场上选择1张可返回手卡的卡作为对象。
	local g=Duel.SelectTarget(tp,c57736667.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置连锁操作信息：预计将所选对象卡返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理函数：若对象卡仍与效果有联系，则将其返回持有者手卡。
function c57736667.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果为原因将对象卡 tc 返回持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ③效果过滤函数：检查墓地卡片是否为「御巫」怪兽且能以通常方式被该效果特殊召唤。
function c57736667.spfilter(c,e,tp)
	return c:IsSetCard(0x18d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果目标函数：校验转移对象（chkc），检查自己怪兽区与魔陷区是否各有空位且墓地有可苏生的「御巫」怪兽。
function c57736667.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c57736667.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区域是否有至少1个可用格子。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔法与陷阱区域是否有至少1个可用格子（用于放置装备的这张卡）。
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己墓地存在至少1只满足 spfilter 的「御巫」怪兽可以成为对象。
		and Duel.IsExistingTarget(c57736667.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向操作者发送选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让操作者在自己墓地选择1只满足 spfilter 的「御巫」怪兽作为对象。
	local g=Duel.SelectTarget(tp,c57736667.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：预计特殊召唤所选对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果处理函数：将对象怪兽特殊召唤（附加离场除外效果），随后将墓地的这张卡装备给它并完成特殊召唤结算。
function c57736667.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果有联系，并以表侧表示开始特殊召唤步骤（SpecialSummonStep）。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽从场上离开的场合除外（赋予离场去向重定向为除外；注：第100行缺失 EFFECT_FLAG_CANNOT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO340】动态施加的单卡离场重定向效果 e1（EFFECT_LEAVE_FIELD_REDIRECT + RESETS_REDIRECT）缺少 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。按 ocgcore/card.cpp:2292 逻辑，filter_effect 会跳过被无效的普通效果；若该怪兽在离场前被效果无效（如技能抽取/无限泡影），离场除外重定向将失效而正常进入墓地。应补充 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1)
		if c:IsRelateToEffect(e) then
			-- 将这张卡自身从墓地作为操作者的装备卡装备给特殊召唤的怪兽 tc。
			Duel.Equip(tp,c,tc)
		end
	end
	-- 结束分解特殊召唤流程，正式完成特殊召唤结算并触发相关时点。
	Duel.SpecialSummonComplete()
end
