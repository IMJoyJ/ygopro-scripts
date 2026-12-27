--陽炎殿の君主
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以包含表侧表示的魔法·陷阱卡的自己场上最多2张卡为对象才能发动。那些卡破坏，这张卡从手卡特殊召唤。这个效果破坏的卡是1张的场合，这张卡在下个回合的结束阶段回到手卡。2张的场合，这张卡得到以下效果。
-- ●只要这张卡在怪兽区域存在，从场上送去对方墓地的怪兽不去墓地而除外。
-- ②：场上的这张卡不会被效果破坏。
local s,id,o=GetID()
-- 注册卡片的全部效果：②不会被效果破坏的永续效果（e1）和①破坏自己场上卡并从手卡特殊召唤的起动效果（e2）。
function s.initial_effect(c)
	-- ②：场上的这张卡不会被效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：以包含表侧表示的魔法·陷阱卡的自己场上最多2张卡为对象才能发动。那些卡破坏，这张卡从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 对象过滤函数：检查卡片是否能成为当前效果的对象。
function s.desfilter1(c,e)
	return c:IsCanBeEffectTarget(e)
end
-- 表侧魔陷过滤函数：检查卡片是否为表侧表示的魔法或陷阱卡。
function s.desfilter2(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 组合校验函数：检查所选卡组中至少包含1张表侧魔陷，且将这些卡离场后自己怪兽区有空位。
function s.fselect(g,tp)
	-- 同时满足包含至少1张表侧魔陷以及破坏离场后有可用怪兽区空位。
	return g:IsExists(s.desfilter2,1,nil) and Duel.GetMZoneCount(tp,g)>0
end
-- ①的目标函数：收集自己场上可选卡，检查并选择1至2张符合组合条件的卡作为对象，并登记破坏与特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己场上所有可成为该效果对象的卡。
	local g=Duel.GetMatchingGroup(s.desfilter1,tp,LOCATION_ONFIELD,0,nil,e)
	if chk==0 then return g:CheckSubGroup(s.fselect,1,2,tp) and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向操作玩家发送选择要破坏的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	local sg=g:SelectSubGroup(tp,s.fselect,false,1,2,tp)
	-- 将选中的1至2张卡设为当前连锁的对象。
	Duel.SetTargetCard(sg)
	-- 登记操作信息：预计破坏选定的1至2张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,#sg,0,0)
	-- 登记操作信息：预计将手卡的本卡自身特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①的效果处理函数：破坏对象卡并将本卡从手卡特殊召唤，再依据实际破坏数量（1张或2张）分别注册下个回合结束阶段回手或得到除外效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取仍与连锁保持联系的对象卡组并应用王家长眠之谷过滤。
	local g=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(),nil)
	-- 破坏选中的对象卡，并判断实际破坏数量是否不为0。
	if Duel.Destroy(g,REASON_EFFECT)~=0 then
		-- 获取本次破坏效果实际破坏的卡片数量。
		local ct=Duel.GetOperatedGroup():GetCount()
		local c=e:GetHandler()
		-- 判断破坏后自己怪兽区域是否仍没有可用空格。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)==0 then
			-- 【误报 / 合法惯用法 YGO402】静态引擎提示 SetCategory 未包含 CATEGORY_TOGRAVE，属误报：卡文①效果本身不包含「送去墓地」处理，此处 Duel.SendtoGrave(c,REASON_EFFECT) 仅是破坏后自己怪兽区仍无空位（无法完成手卡特召）时的规则兜底处理，按 ygopro 规范不应添加 CATEGORY_TOGRAVE（以免误触发分类检测）。另附注：该送墓判断写在 if not c:IsRelateToChain() then return end 之前，顺序略欠严谨。
			Duel.SendtoGrave(c,REASON_EFFECT)
		end
		if not c:IsRelateToChain() then return end
		-- 将本卡从手卡表侧表示特殊召唤到自己场上，并判断特召是否成功。
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
			if ct==1 then
				c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))  --"只把1张卡破坏"
				-- 这个效果破坏的卡是1张的场合，这张卡在下个回合的结束阶段回到手卡。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e1:SetCode(EVENT_PHASE+PHASE_END)
				e1:SetCountLimit(1)
				e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
				-- 记录目标回合数为当前回合数加1（即下个回合）。
				e1:SetLabel(Duel.GetTurnCount()+1)
				e1:SetLabelObject(e:GetHandler())
				e1:SetCondition(s.thcon)
				e1:SetOperation(s.thop)
				-- 将该结束阶段回手延迟效果注册到玩家tp。
				Duel.RegisterEffect(e1,tp)
			else
				-- 2张的场合，这张卡得到以下效果。●只要这张卡在怪兽区域存在，从场上送去对方墓地的怪兽不去墓地而除外。
				local e2=Effect.CreateEffect(c)
				e2:SetDescription(aux.Stringid(id,2))  --"得到效果"
				e2:SetType(EFFECT_TYPE_FIELD)
				e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CLIENT_HINT)
				e2:SetCode(EFFECT_TO_GRAVE_REDIRECT)
				e2:SetRange(LOCATION_MZONE)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				e2:SetValue(LOCATION_REMOVED)
				e2:SetTarget(s.rmtg)
				c:RegisterEffect(e2)
			end
		end
	end
end
-- 除外重定向效果的目标过滤：仅作用于原本持有者为对方、当前在场上且为怪兽的卡。
function s.rmtg(e,c)
	return c:GetOwner()~=e:GetHandlerPlayer() and c:IsLocation(LOCATION_ONFIELD) and c:IsType(TYPE_MONSTER)
end
-- 下个回合结束阶段回手的条件函数：若本卡仍保留标记且当前回合数等于记录的目标回合数则返回 true，否则重置并注销该效果。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(id)~=0 then
		-- 判断当前回合数是否等于记录的下个回合数。
		return Duel.GetTurnCount()==e:GetLabel()
	else
		e:Reset()
		return false
	end
end
-- 下个回合结束阶段回手的处理函数：将记录的本卡返回持有者手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 执行回手操作，将本卡返回持有者手卡。
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
end
