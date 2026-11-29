--六花深聖ティアドロップ
local s,id,o=GetID()
-- 初始化卡片效果：登记关联卡号、设置超量召唤手续及叠放条件、苏生限制，并注册取除素材送墓魔陷与追加解放怪兽、以及怪兽被解放时吸取对方墓地卡作为素材的两个效果。
function s.initial_effect(c)
	-- 记录这张卡的卡面文本记述了「六花圣 泪滴花束雪花莲」（33779875）。
	aux.AddCodeList(c,33779875)
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_PLANT),10,2,s.ovfilter,aux.Stringid(id,2))
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：自己·对方回合，把这张卡的超量素材任意数量（最多6个）取除才能发动。选取除数量的场上的魔法·陷阱卡送去墓地。那之后，这个效果把卡送去墓地的场合，可以选场上1只怪兽解放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_RELEASE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.tgcost)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	-- ②：这张卡以外的怪兽被解放的场合发动。选自己场上1只植物族超量怪兽，把对方墓地1张卡作为那只怪兽的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_RELEASE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.mtcon)
	e2:SetTarget(s.mttg)
	e2:SetOperation(s.mtop)
	c:RegisterEffect(e2)
end
-- 升阶叠放过滤条件：判断是否为自己场上表侧表示的「六花圣 泪滴花束雪花莲」。
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(33779875)
end
-- 过滤条件：判断是否为场上可送去墓地的魔法·陷阱卡。
function s.tgfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGrave()
end
-- ①效果的代价函数：统计场上可送墓的魔陷数量（上限6），取除1到该数量的超量素材并把实际取除数保存至Label。
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	-- 统计双方场上可送去墓地的魔法·陷阱卡总数。
	local ct=Duel.GetMatchingGroupCount(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if ct>6 then ct=6 end
	local st=e:GetHandler():RemoveOverlayCard(tp,1,ct,REASON_COST)
	e:SetLabel(st)
end
-- ①效果的目标设定函数：检查双方场上是否存在至少1张可送墓的魔法·陷阱卡，并登记送墓操作信息。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上是否存在至少1张可送去墓地的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向引擎登记连锁操作信息：将场上的卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
end
-- ①效果的处理函数：选等量于代价取除数的场上魔陷送墓；若有卡实际进入墓地且场上有可被效果解放的怪兽，可追加选择1只怪兽解放。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方场上可送墓的魔法·陷阱卡是否仍不少于代价取除的数量，不足则中止处理。
	if not Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetLabel(),nil) then return end
	-- 向自己发送提示信息，要求选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从双方场上选择数量等于代价取除数的魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetLabel(),e:GetLabel(),nil)
	if g:GetCount()>0 then
		-- 为选中的魔法·陷阱卡播放被选为对象的提示动画。
		Duel.HintSelection(g)
		-- 以效果为原因将选中的卡送去墓地，并确认至少有1张卡实际进入了墓地。
		if Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
			-- 检查双方怪兽区是否存在可被效果解放的怪兽。
			and Duel.IsExistingMatchingCard(Card.IsReleasableByEffect,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
			-- 询问自己是否要追加执行解放场上1只怪兽的可选处理。
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			-- 向自己发送提示信息，要求选择要解放的怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
			-- 让玩家从双方怪兽区选择1只可被效果解放的怪兽。
			local rg=Duel.SelectMatchingCard(tp,Card.IsReleasableByEffect,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
			local tc=rg:GetFirst()
			if tc then
				-- 中断当前效果处理，使后续解放怪兽的处理视为与送墓不同时进行。
				Duel.BreakEffect()
				-- 为选中的怪兽播放被选为对象的提示动画。
				Duel.HintSelection(rg)
				-- 以效果为原因解放选中的怪兽。
				Duel.Release(rg,REASON_EFFECT)
			end
		end
	end
end
-- 过滤条件：判断被解放的卡是否为非魔陷区的怪兽或曾位于怪兽区的卡。
function s.cfilter(c)
	return (c:IsType(TYPE_MONSTER) and not c:IsPreviousLocation(LOCATION_SZONE)) or c:IsPreviousLocation(LOCATION_MZONE)
end
-- ②效果的发动条件函数：判断被解放的卡中是否包含满足条件的怪兽且不包含自身。
function s.mtcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil) and not eg:IsContains(e:GetHandler())
end
-- ②效果的目标设定函数：必发效果直接通过检查，并登记使对方墓地1张卡离开墓地的操作信息。
function s.mttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记连锁操作信息：使对方墓地的1张卡离开墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,1-tp,LOCATION_GRAVE)
end
-- 过滤条件：判断是否为自己场上不受此效果影响的表侧植物族超量怪兽，且对方墓地存在可补充的素材。
function s.xyzfilter(c,e,tp)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRace(RACE_PLANT) and not c:IsImmuneToEffect(e)
		-- 检查对方墓地中是否存在不受王家长眠之谷影响且可成为超量素材的卡。
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.mtfilter),tp,0,LOCATION_GRAVE,1,nil,e)
end
-- 过滤条件：判断卡片是否能成为超量素材且不受当前效果免疫。
function s.mtfilter(c,e)
	return c:IsCanOverlay() and not (e and c:IsImmuneToEffect(e))
end
-- ②效果的处理函数：选自己场上1只植物族超量怪兽，并从对方墓地选1张不受王家长眠之谷影响的卡作为其超量素材。
function s.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在可补充超量素材的植物族超量怪兽。
	if Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) then
		-- 让玩家从自己怪兽区选择1只植物族超量怪兽。
		local g=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
		if g and g:GetCount()>0 then
			-- 为选中的植物族超量怪兽播放被选为对象的提示动画。
			Duel.HintSelection(g)
		end
		local xc=g:GetFirst()
		-- 向自己发送提示信息，要求选择要作为超量素材的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
		-- 让玩家从对方墓地选择1张不受王家长眠之谷影响的可叠放卡。
		local mg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.mtfilter),tp,0,LOCATION_GRAVE,1,1,nil,e)
		if mg:GetCount()>0 then
			-- 将选中的对方墓地卡片叠放到选中的植物族超量怪兽下方作为超量素材。
			Duel.Overlay(xc,mg)
		end
	end
end
