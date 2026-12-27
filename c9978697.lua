--X－セイバー ペリナ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。从卡组把「X-剑士 佩里娜」以外的2只「X-剑士」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段破坏。
-- ②：这张卡作为「X-剑士」同调怪兽的同调素材送去墓地的场合才能发动。从以下选1个适用。
-- ●那只怪兽在同1次的战斗阶段中可以作2次攻击。
-- ●那只怪兽可以直接攻击。
local s,id,o=GetID()
-- 注册卡片初始效果：创建①效果的召唤成功版本 e1、克隆为特殊召唤成功版本 e2（共用卡名1回合1次），以及作为「X-剑士」同调素材送墓触发的②效果 e3（另设卡名1回合1次）。
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。从卡组把「X-剑士 佩里娜」以外的2只「X-剑士」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡作为「X-剑士」同调怪兽的同调素材送去墓地的场合才能发动。从以下选1个适用。●那只怪兽在同1次的战斗阶段中可以作2次攻击。●那只怪兽可以直接攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"赋予效果"
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.eacon)
	e3:SetTarget(s.eatg)
	e3:SetOperation(s.eaop)
	c:RegisterEffect(e3)
end
-- ①效果的发动代价函数：检测时确认这张卡能作为代价送去墓地，支付代价时将这张卡送去墓地。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将这张卡以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ①效果特殊召唤的怪兽过滤器：筛选卡名含有「X-剑士」（0x100d）、不是「X-剑士 佩里娜」自身，且可以被此效果特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x100d) and not c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动检测函数：确认将这张卡离场后自己至少有2个可用怪兽区、未受「青眼精灵龙」（59822133）禁止同时特招2只以上怪兽的效果影响，且卡组存在至少2只符合条件的「X-剑士」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：扣除即将作为代价送墓的这张卡自身所占格子后，自己怪兽区至少有2个空位。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>1
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 发动前检查：确认卡组中至少存在2只满足 s.spfilter 条件的「X-剑士」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,2,nil,e,tp) end
	-- 设置当前连锁的操作信息：包含特殊召唤分类，预计从自己卡组特殊召唤2只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：再次检查空位与「青眼精灵龙」限制，从卡组选2只满足条件的「X-剑士」怪兽表侧表示同时特殊召唤，打上带 fid 标签的标记效果，并注册结束阶段将其破坏的持续效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,59822133) then
		-- 向发动方玩家发送选择提示：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动方从卡组中恰好选择2只符合 s.spfilter 条件的「X-剑士」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,2,2,nil,e,tp)
		if g:GetCount()>0 then
			local fid=c:GetFieldID()
			-- 遍历刚选出的2只怪兽组成的卡片组 g，逐只执行分步特殊召唤与标记。
			for tc in aux.Next(g) do
				-- 将当前遍历到的怪兽 tc 以表侧表示分步特殊召唤到自己场上（与随后的 SpecialSummonComplete 配合实现同时特招）。
				Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
				tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
			end
			-- 结束分步特殊召唤流程，统一结算两只怪兽的同时特殊召唤成功事件与状态更新。
			Duel.SpecialSummonComplete()
			g:KeepAlive()
			-- 这个效果特殊召唤的怪兽在结束阶段破坏。（本片段同时包含后续 desfilter/descon/desop 辅助函数及②效果 eacon/eatg/eaop 的代码上下文）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			e1:SetCountLimit(1)
			e1:SetLabel(fid)
			e1:SetLabelObject(g)
			e1:SetCondition(s.descon)
			e1:SetOperation(s.desop)
			-- 将结束阶段破坏的持续效果 e1 注册给发动方玩家 tp。
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 标记过滤器：判断卡片是否仍带有与本次特招对应的 fid 标记（离场或里侧反转后标记重置，不再破坏）。
function s.desfilter(c,fid)
	return c:GetFlagEffectLabel(id)==fid
end
-- 结束阶段破坏效果的触发条件函数：若所记录卡片组中已无带对应标记的卡，则释放卡片组、重置本效果并返回 false；否则返回 true 执行破坏。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if not g:IsExists(s.desfilter,1,nil,e:GetLabel()) then
		g:DeleteGroup()
		e:Reset()
		return false
	else
		return true
	end
end
-- 结束阶段破坏效果的处理函数：显示本卡动画提示后，筛选仍带对应标记的怪兽并以效果原因将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方显示本卡（9978697）的发动提示动画，标明正在处理不入连锁的结束阶段破坏效果。
	Duel.Hint(HINT_CARD,0,id)
	local g=e:GetLabelObject()
	local tg=g:Filter(s.desfilter,nil,e:GetLabel())
	-- 将仍带有本次特招标记的怪兽以效果原因（REASON_EFFECT）破坏。
	Duel.Destroy(tg,REASON_EFFECT)
end
-- ②效果的发动条件函数：判断这张卡是否在墓地、是否因同调素材原因（REASON_SYNCHRO）送墓，且以其为素材的同调怪兽是否属于「X-剑士」（0x100d）系列。
function s.eacon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
		and e:GetHandler():GetReasonCard():IsSetCard(0x100d)
end
-- ②效果的发动检测与目标关联函数：确认以其为素材的同调怪兽 sc 的素材包含本卡且为同调召唤成功，然后用 Duel.SetTargetCard(sc) 建立不取对象的连锁关联。
function s.eatg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local sc=c:GetReasonCard()
	if chk==0 then return sc:GetMaterial():IsContains(c) and sc:IsSummonType(SUMMON_TYPE_SYNCHRO) end
	-- 将作为理由卡的「X-剑士」同调怪兽 sc 记录到当前连锁的对象关联中，以便结算时校验其是否仍在场且与效果相关。
	Duel.SetTargetCard(sc)
end
-- ②效果的处理函数：若该同调怪兽仍与连锁相关且位于怪兽区，则让发动方在「2次攻击」和「直接攻击」中二选一并赋予对应效果（注意直接攻击分支第121与123行重复调用 SetProperty 导致前值被覆盖）。
function s.eaop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取先前通过 Duel.SetTargetCard(sc) 记录的那只「X-剑士」同调怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsLocation(LOCATION_MZONE) then
		-- 让发动方玩家在「2次攻击」和「直接攻击」两个选项中选择要适用的一项。
		local op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"2次攻击/直接攻击"
		if op==0 then
			-- ●那只怪兽在同1次的战斗阶段中可以作2次攻击。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,4))  --"可以作2次攻击（X-剑士 佩里娜）"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EXTRA_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		else
			-- ●那只怪兽可以直接攻击。（【缺陷提示】第121行设置的 EFFECT_FLAG_CANNOT_DISABLE 被第123行 SetProperty(EFFECT_FLAG_CLIENT_HINT) 直接覆盖丢失）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,5))  --"可以直接攻击（X-剑士 佩里娜）"
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			-- 【真实缺陷/YGO323】对新建效果 e1 重复调用 SetProperty：此前第121行已调用 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，但 ocgcore 的 effect_set_property（libeffect.cpp:234）直接覆盖非内部标志位而不会按位或合并。结果 EFFECT_FLAG_CANNOT_DISABLE 被静默覆盖丢失，使直接攻击赋予效果不再具备不能被无效的标志（且与 op==0 分支未保持一致）；应按裁定意图合并为 EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT，或若无需则删除第121行多余调用。
			e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e1:SetCode(EFFECT_DIRECT_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
