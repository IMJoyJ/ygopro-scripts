--ワーム・アグリィ
-- 效果：
-- 把这张卡解放对名字带有「异虫」的爬虫类族怪兽的上级召唤成功时，自己墓地存在的这张卡可以在对方场上表侧攻击表示特殊召唤。
-- 【真实缺陷/YGO251】卡文明确限定「对名字带有『异虫』的爬虫类族怪兽的上级召唤成功时」（官方 FAQ 亦同样强调），但脚本中未出现 RACE_REPTILE；具体在第17行 c76683171.spcon 仅判定 c:GetReasonCard():IsSetCard(0x3e)，漏掉了 and c:GetReasonCard():IsRace(RACE_REPTILE)。若存在非爬虫类族的「异虫」怪兽或被效果改变种族的「异虫」怪兽上级召唤成功，将会错误地允许发动此效果。正确思路：在 spcon 中补上 c:GetReasonCard():IsRace(RACE_REPTILE)
function c76683171.initial_effect(c)
	-- 把这张卡解放对名字带有「异虫」的爬虫类族怪兽的上级召唤成功时，自己墓地存在的这张卡可以在对方场上表侧攻击表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(76683171,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetCondition(c76683171.spcon)
	e1:SetTarget(c76683171.sptg)
	e1:SetOperation(c76683171.spop)
	c:RegisterEffect(e1)
end
-- 发动条件：这张卡因被解放用于上级召唤而位于墓地，且上级召唤成功的怪兽是「异虫」(0x3e)怪兽（【缺陷】漏判种族 IsRace(RACE_REPTILE)，详见第4行诊断）
function c76683171.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_SUMMON and c:GetReasonCard():IsSetCard(0x3e)
end
-- 发动目标检测与操作信息：检查对方主要怪兽区是否有空位且这张卡能否被表侧攻击表示特召到对方场上
function c76683171.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认对方主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK,1-tp) end
	-- 设置当前连锁的操作信息：预计将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果处理：若这张卡仍与当前效果关联，则将其表侧攻击表示特殊召唤到对方场上
function c76683171.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以无召唤方式、表侧攻击表示把这张卡特殊召唤到对方(1-tp)场上
		Duel.SpecialSummon(c,0,tp,1-tp,false,false,POS_FACEUP_ATTACK)
	end
end
