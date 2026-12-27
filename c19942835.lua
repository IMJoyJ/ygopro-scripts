--アンデット・リボーン
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以自己或者对方的墓地1只不死族怪兽为对象才能发动。从自己的卡组·额外卡组把1只那只怪兽的同名怪兽除外，作为对象的怪兽在自己场上特殊召唤。
-- ②：这张卡在墓地存在的场合才能发动。选除外的1只自己的不死族怪兽回到卡组，这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
function c19942835.initial_effect(c)
	-- 效果①：这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：以自己或者对方的墓地1只不死族怪兽为对象才能发动。从自己的卡组·额外卡组把1只那只怪兽的同名怪兽除外，作为对象的怪兽在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(19942835,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,19942835)
	e1:SetTarget(c19942835.target)
	e1:SetOperation(c19942835.activate)
	c:RegisterEffect(e1)
	-- 效果②：这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：这张卡在墓地存在的场合才能发动。选除外的1只自己的不死族怪兽回到卡组，这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(19942835,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,19942835)
	e2:SetTarget(c19942835.settg)
	e2:SetOperation(c19942835.setop)
	c:RegisterEffect(e2)
end
-- 同名卡过滤器：检查卡片c是否与对象怪兽sc同名且可被除外；内部第28行使用GetCode()==判定存在YGO103缺陷
function c19942835.rmfilter(c,sc)
	-- 【真缺陷/YGO103】在ocgcore/libcard.cpp中，Card.GetCode()对双卡名/追加卡名卡会返回2个值（code1, otcode），而Lua的==只比较两侧各自的第一个返回值，会丢弃第二卡名导致漏判。应改为c:IsCode(sc:GetCode())（sc:GetCode()位于末尾会展开全部返回值，并由IsCode逐一比对c的两个卡名）。
	return c:GetCode()==sc:GetCode() and c:IsAbleToRemove()
end
-- ①效果对象过滤器：不死族、可被我方特殊召唤，且我方卡组或额外卡组中存在至少1只其同名且可除外的卡
function c19942835.spfilter(c,e,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查我方卡组或额外卡组中是否存在至少1只满足同名且可除外条件的卡
		and Duel.IsExistingMatchingCard(c19942835.rmfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,c)
end
-- ①效果Target处理：检查我方怪兽区有空位且双方墓地存在合格的不死族怪兽对象
function c19942835.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c19942835.spfilter(chkc,e,tp) end
	-- 发动时检查我方怪兽区域是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己或对方墓地中是否存在至少1只满足苏生与同名除外条件的怪兽作为对象
		and Duel.IsExistingTarget(c19942835.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向我方提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己或对方墓地选取1只合格的不死族怪兽作为本连锁对象
	local g=Duel.SelectTarget(tp,c19942835.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	-- 登记本次连锁涉及特殊召唤1只对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	-- 登记本次连锁涉及从我方卡组或额外卡组除外1张不确定卡片的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 执行①效果处理：从卡组或额外卡组选择1只对象同名怪兽表侧表示除外，成功且确实进入除外区后再将对象怪兽特殊召唤至我方场上。（小瑕疵：未先判断tc:IsRelateToEffect(e)就执行SelectMatchingCard，若对象在处理前离墓仍会多余弹出一次选择框，但不会真正除外或特召。）
function c19942835.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁发动时选取的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 向我方提示选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从我方卡组或额外卡组选取1只对象同名怪兽（注：此行位于tc:IsRelateToEffect(e)判定之前，若对象已离墓仍会触发选择操作）
	local rc=Duel.SelectMatchingCard(tp,c19942835.rmfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,tc):GetFirst()
	-- 确认对象怪兽仍与本效果关联、已选出同名怪兽且将其表侧表示除外成功并实际位于除外区
	if tc:IsRelateToEffect(e) and rc and Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)>0 and rc:IsLocation(LOCATION_REMOVED) then
		-- 将对象怪兽表侧表示特殊召唤至我方场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果过滤器：我方除外区中表侧表示、不死族且可返回卡组的怪兽
function c19942835.setfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_ZOMBIE) and c:IsAbleToDeck()
end
-- ②效果Target处理：检查自身当前可被盖放且我方除外区存在至少1只合格的不死族怪兽
function c19942835.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable()
		-- 检查我方除外区是否存在至少1只表侧表示且可返回卡组的不死族怪兽
		and Duel.IsExistingMatchingCard(c19942835.setfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 登记本连锁涉及使墓地中的这张卡离开墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- 执行②效果处理：选我方除外区1只合格不死族怪兽洗回卡组，成功且自身仍与效果关联则盖放回我方场上并附加离场除外限制（发动被无效时按FAQ fid=23289/24269不适用离场除外）
function c19942835.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向我方提示选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从我方除外区选取1只表侧表示且可返回卡组的不死族怪兽
	local g=Duel.SelectMatchingCard(tp,c19942835.setfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		-- 高亮提示所选的除外区怪兽
		Duel.HintSelection(g)
		-- 将所选怪兽洗回卡组；若成功且自身仍与效果关联则尝试将自身盖放至我方场上
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and Duel.SSet(tp,c)~=0 then
			-- 这个效果盖放的这张卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e1)
		end
	end
end
