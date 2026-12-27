--ファーニマル・エンジェル
-- 效果：
-- ←8 【灵摆】 8→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：以自己墓地1只「毛绒动物」怪兽或者「锋利小鬼」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
-- 【怪兽效果】
-- 这个卡名的怪兽效果1回合只能使用1次。
-- ①：把这张卡解放，以自己墓地1只「魔玩具」融合怪兽为对象才能发动。选1张手卡丢弃，作为对象的怪兽特殊召唤。
function c45215225.initial_effect(c)
	-- 为这张灵摆怪兽添加灵摆属性，注册灵摆卡的发动与灵摆召唤相关默认机制
	aux.EnablePendulumAttribute(c)
	-- ←8 【灵摆】 8→ 这个卡名的灵摆效果1回合只能使用1次。①：以自己墓地1只「毛绒动物」怪兽或者「锋利小鬼」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,45215225)
	e1:SetTarget(c45215225.sptg)
	e1:SetOperation(c45215225.spop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】 这个卡名的怪兽效果1回合只能使用1次。①：把这张卡解放，以自己墓地1只「魔玩具」融合怪兽为对象才能发动。选1张手卡丢弃，作为对象的怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,45215226)
	e2:SetCost(c45215225.spcost)
	e2:SetTarget(c45215225.sptg2)
	e2:SetOperation(c45215225.spop2)
	c:RegisterEffect(e2)
end
-- 灵摆效果①的墓地怪兽筛选函数：必须是「毛绒动物」（0xa9）或「锋利小鬼」（0xc3）怪兽且可被自己特殊召唤
function c45215225.filter(c,e,tp)
	return c:IsSetCard(0xa9,0xc3) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 灵摆效果①的取对象与发动检查函数：检查自己墓地对象及怪兽区空位并设置特殊召唤操作信息
function c45215225.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c45215225.filter(chkc,e,tp) end
	-- 检查自己墓地是否存在至少1只满足条件的「毛绒动物」或「锋利小鬼」怪兽且能成为对象
	if chk==0 then return Duel.IsExistingTarget(c45215225.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查自己主要怪兽区是否有至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向自己玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的怪兽作为本次连锁的对象
	local g=Duel.SelectTarget(tp,c45215225.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：预计特殊召唤作为对象的那1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 灵摆效果①的处理函数：在自身仍在场时特殊召唤对象怪兽，并施加本回合从额外卡组只能特殊召唤融合怪兽的限制
function c45215225.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取本次连锁取对象的那1只墓地怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c45215225.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 把限制从额外卡组特殊召唤非融合怪兽的场地持续效果注册给玩家自己
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制判断函数：若要特殊召唤的怪兽来自额外卡组且不是融合怪兽，则禁止特殊召唤
function c45215225.splimit(e,c)
	return not c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
-- 怪兽效果①的代价函数：检查这张卡自身能否解放并将其作为代价解放
function c45215225.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡自身作为效果发动的代价解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 怪兽效果①的墓地怪兽筛选函数：必须是「魔玩具」（0xad）融合怪兽且可被自己特殊召唤
function c45215225.filter2(c,e,tp)
	return c:IsSetCard(0xad) and c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 怪兽效果①的取对象与发动检查函数：检查手卡、怪兽区空位和墓地对象，并设置自身丢手卡与特殊召唤操作信息
function c45215225.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c45215225.filter2(chkc,e,tp) end
	-- 检查自己手卡数量大于0以及解放自身后怪兽区是否有空位。【严重真缺陷/YGO355】：这张卡是可从额外卡组灵摆召唤进入额外怪兽区（EMZ）的灵摆怪兽！此处使用Duel.GetLocationCount(tp,LOCATION_MZONE)>-1，当自己主怪兽区5格全满且这张卡位于EMZ时，GetLocationCount只统计主怪兽区返回0，0>-1为true会误判有空位而允许发动！解放自身后主怪兽区依然没有空位，墓地苏生的融合怪兽不能进EMZ，导致spop2直接return形成白白解放自己的非法空发。应改用Duel.GetMZoneCount(tp,e:GetHandler())>0精确检查自身离场后的主怪兽区空位
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己墓地是否存在至少1只满足条件的「魔玩具」融合怪兽且能成为对象
		and Duel.IsExistingTarget(c45215225.filter2,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的「魔玩具」融合怪兽作为本次连锁的对象
	local g=Duel.SelectTarget(tp,c45215225.filter2,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：预计丢弃自己1张手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	-- 设置当前连锁的操作信息：预计特殊召唤作为对象的那1只融合怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 怪兽效果①的处理函数：确认怪兽区仍有空位后先丢弃1张手卡，若丢弃成功且对象仍与效果关联，则将其特殊召唤
function c45215225.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否有可用空位，若无则直接结束处理（受第70行缺陷影响，从EMZ解放发动时会在此直接中断导致空发）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 让自己选1张手卡作为效果丢弃；若未能成功丢弃则不进行后续特殊召唤
	if Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)==0 then return end
	local c=e:GetHandler()
	-- 获取本次连锁取对象的那1只「魔玩具」融合怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将作为对象的「魔玩具」融合怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
