--DDDD偉次元王アーク・クライシス
-- 效果：
-- ←13 【灵摆】 13→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：以自己场上的「契约书」卡任意数量为对象才能发动。那些卡破坏。那之后，可以把最多有破坏数量的「死伟王」灵摆怪兽从卡组·额外卡组特殊召唤。
-- 【怪兽效果】
-- 恶魔族的融合·同调·超量·灵摆怪兽各1只合计4只
-- 「DDDD 伟次元王 弧线危机神」1回合1次用融合召唤以及以下方法才能特殊召唤。
-- ●把自己的场上·墓地的上记的卡除外的场合可以从额外卡组（里侧）特殊召唤。
-- ①：这张卡特殊召唤的场合才能发动。对方场上的全部表侧表示怪兽的效果无效化。
-- ②：这张卡可以向对方怪兽全部各作1次攻击。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤限制、融合与接触融合手续、灵摆属性及各效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合素材条件：恶魔族的融合·同调·超量·灵摆怪兽各1只合计4只（不允许融合代替素材，允许被融合召唤）
	aux.AddFusionProcMix(c,false,true,s.fusfilter1,s.fusfilter2,s.fusfilter3,s.fusfilter4)
	-- 设置接触融合（非融合魔法特召）手续：当本回合未用此卡名特召方式出场时，可将自己场上·墓地符合条件的素材除外从额外卡组特殊召唤
	aux.AddContactFusionProcedure(c,s.fsmfiler(c),LOCATION_MZONE+LOCATION_GRAVE,0,Duel.Remove,POS_FACEUP,REASON_SPSUMMON)
	-- 为这张卡启用灵摆怪兽属性（灵摆刻度13），不自动注册灵摆卡的发动效果
	aux.EnablePendulumAttribute(c,false)
	-- 「DDDD 伟次元王 弧线危机神」1回合1次用融合召唤以及以下方法才能特殊召唤。（记录本回合已以此方式特殊召唤的辅助效果）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetCondition(s.condition)
	e0:SetOperation(s.regop)
	c:RegisterEffect(e0)
	-- 「DDDD 伟次元王 弧线危机神」1回合1次用融合召唤以及以下方法才能特殊召唤。●把自己的场上·墓地的上记的卡除外的场合可以从额外卡组（里侧）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	-- 这个卡名的灵摆效果1回合只能使用1次。①：以自己场上的「契约书」卡任意数量为对象才能发动。那些卡破坏。那之后，可以把最多有破坏数量的「死伟王」灵摆怪兽从卡组·额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"破坏效果"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ①：这张卡特殊召唤的场合才能发动。对方场上的全部表侧表示怪兽的效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
	-- ②：这张卡可以向对方怪兽全部各作1次攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_ATTACK_ALL)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,2))  --"放置灵摆区域"
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCondition(s.pencon)
	e5:SetTarget(s.pentg)
	e5:SetOperation(s.penop)
	c:RegisterEffect(e5)
end
s.material_type=TYPE_SYNCHRO
-- 生成接触融合素材过滤函数，绑定召唤玩家所在的卡片自身以检查1回合1次的标记
function s.fsmfiler(ec)
	return	function(c)
				-- 过滤条件：素材卡必须可以作为代价除外，且控制者本回合尚未以该卡的融合/接触融合方式特殊召唤过此卡名
				return c:IsAbleToRemoveAsCost() and Duel.GetFlagEffect(ec:GetControler(),id)==0
			end
end
-- 融合素材1过滤：恶魔族融合怪兽
function s.fusfilter1(c)
	return c:IsRace(RACE_FIEND) and c:IsFusionType(TYPE_FUSION)
end
-- 融合素材2过滤：恶魔族同调怪兽
function s.fusfilter2(c)
	return c:IsRace(RACE_FIEND) and c:IsFusionType(TYPE_SYNCHRO)
end
-- 融合素材3过滤：恶魔族超量怪兽
function s.fusfilter3(c)
	return c:IsRace(RACE_FIEND) and c:IsFusionType(TYPE_XYZ)
end
-- 融合素材4过滤：恶魔族灵摆怪兽
function s.fusfilter4(c)
	return c:IsRace(RACE_FIEND) and c:IsFusionType(TYPE_PENDULUM)
end
-- 辅助效果的发动条件：自身是通过融合召唤出场，或是通过自身效果（接触融合）特殊召唤成功时
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or re:GetHandler()==c
end
-- 辅助效果操作：为召唤玩家注册本回合已使用过特殊召唤次数的标识效果
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 为玩家tp注册持续到回合结束时的id标识效果，用于限制1回合1次
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
end
-- 特殊召唤条件检查：仅当这张卡处于额外卡组里侧表示时，允许在满足条件的情况下通过融合召唤且本回合未注册标识时特殊召唤
function s.splimit(e,se,sp,st)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_EXTRA) and c:IsFacedown() then
		-- 检查召唤方式为融合召唤，且特殊召唤玩家sp本回合尚未注册过id标识效果
		return st&SUMMON_TYPE_FUSION==SUMMON_TYPE_FUSION and Duel.GetFlagEffect(sp,id)==0
	end
	return false
end
-- 灵摆效果对象过滤：表侧表示的「契约书」卡（0xae）
function s.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xae)
end
-- 灵摆效果的target函数：检查自己场上是否存在可破坏的「契约书」卡并选取任意数量作为对象；注意第102行对象转移校验存在缺陷，缺少控制者与字段/表侧过滤
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】if chkc then 分支仅检查了 chkc:IsOnField()，缺少控制者限定 chkc:IsControler(tp) 及过滤条件 s.desfilter(chkc)。当受到对象转移效果影响时，可能将对象错误改指到对方场上的卡、里侧卡或非「契约书」卡上，与卡文「以自己场上的「契约书」卡任意数量为对象」及同函数单侧 Duel.IsExistingTarget 矛盾。应改为 if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and s.desfilter(chkc) end
	if chkc then return chkc:IsOnField() end
	-- 发动条件检查：确认自己场上至少存在1张满足s.desfilter的可取对象卡
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向己方玩家发送选择要破坏的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从自己场上选取1至99张（任意数量）表侧表示「契约书」卡作为效果对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_ONFIELD,0,1,99,nil)
	-- 设置操作信息：预计破坏所选中的对象卡片组g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 特殊召唤过滤：检查「死伟王」灵摆怪兽能否被特殊召唤，并按其所在区域（额外卡组/卡组）分别判定可用怪兽格数
function s.spfilter(c,e,tp)
	if not (c:IsSetCard(0x1d0) and c:IsType(TYPE_PENDULUM) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
	if c:IsLocation(LOCATION_EXTRA) then
		-- 若目标怪兽在额外卡组，检查是否有可用的额外卡组特殊召唤怪兽区格子
		return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	else
		-- 若目标怪兽在卡组，检查自己主要怪兽区是否有空格
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	end
end
-- 额外卡组里侧融合/同调/超量怪兽过滤（用于计算额外怪兽区占用槽位）
function s.exfilter2(c)
	return c:IsLocation(LOCATION_EXTRA) and c:IsFacedown() and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
end
-- 额外卡组表侧灵摆或连接怪兽过滤（用于计算受额外连接限制的格子槽位）
function s.exfilter3(c)
	return c:IsLocation(LOCATION_EXTRA) and (c:IsType(TYPE_LINK) or (c:IsFaceup() and c:IsType(TYPE_PENDULUM)))
end
-- 子集校验函数：检查同时特殊召唤的怪兽组合不超过总可用格数、卡组格数、各类额外格数以及额外特召次数限制
function s.gcheck(g,ft1,ft2,ft3,ect,ft)
	return #g<=ft
		and g:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=ft1
		and g:FilterCount(s.exfilter2,nil)<=ft2
		and g:FilterCount(s.exfilter3,nil)<=ft3
		and g:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=ect
end
-- 灵摆效果操作：破坏对象卡，若实际破坏至少1张且存在可特殊召唤的「死伟王」灵摆怪兽，计算各区域可用格子与限制效果后，由玩家决定是否从卡组·额外卡组特殊召唤最多等于破坏数量的怪兽
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡并过滤出仍与本次连锁保持联系的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToChain,nil)
	-- 以效果原因破坏对象卡，若实际破坏数量为0则终止后续处理
	if Duel.Destroy(g,REASON_EFFECT)==0 then return end
	-- 获取本次破坏操作实际成功破坏的卡片组
	local og=Duel.GetOperatedGroup()
	-- 检查【召唤之门】(29724053)是否生效及本回合剩余额外卡组特殊召唤次数
	local ect1=c29724053 and Duel.IsPlayerAffectedByEffect(tp,29724053) and c29724053[tp]
	-- 检查【炽焰狂怒】(92345028)的额外卡组特殊召唤次数限制是否生效
	local ect2=aux.ExtraDeckSummonCountLimit and Duel.IsPlayerAffectedByEffect(tp,92345028)
	-- 如果成功破坏了至少1张卡，且卡组或额外卡组中存在可特殊召唤的「死伟王」灵摆怪兽
	if og:GetCount()>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp) then
		local ct=og:GetCount()
		-- 获取自己主要怪兽区当前可用空格数（供卡组怪兽特殊召唤）
		local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
		-- 获取可供里侧融合·同调·超量怪兽从额外卡组出场的格子数
		local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ)
		-- 获取可供表侧灵摆或连接怪兽从额外卡组出场的格子数
		local ft3=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM+TYPE_LINK)
		-- 获取自己场上总的可用怪兽区格子数
		local ft=Duel.GetUsableMZoneCount(tp)
		if ect1 and ect1>ft2 then ft2=ect1 end
		if ect1 and ect1>ft3 then ft3=ect1 end
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then
			if ft1>0 then ft1=1 end
			if ft2>0 then ft2=1 end
			if ft3>0 then ft3=1 end
			ft=1
		end
		if ect2 and ect2<1 then
			if ft2>0 then ft2=0 end
			if ft3>0 then ft3=0 end
		end
		local loc=0
		if ft1>0 then loc=loc+LOCATION_DECK end
		if (not ect1 or ect1>0) and ft>0 and (ft2>0 or ft3>0) then loc=loc+LOCATION_EXTRA end
		if loc==0 then return end
		-- 获取当前允许特殊召唤区域（卡组/额外卡组）内满足s.spfilter的所有候选怪兽
		local sg=Duel.GetMatchingGroup(s.spfilter,tp,loc,0,nil,e,tp)
		if not ect1 then ect1=ft end
		if sg:GetCount()==0 or not sg:CheckSubGroup(s.gcheck,1,ct,ft1,ft2,ft3,ect1,ft)
			-- 若候选为空、不存在合法子集或玩家选择不特殊召唤，则直接结束效果处理
			or not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end  --"是否特殊召唤？"
		-- 中断效果处理，使破坏与后续特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 向己方玩家发送选择要特殊召唤的怪兽的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local rg=sg:SelectSubGroup(tp,s.gcheck,false,1,ct,ft1,ft2,ft3,ect1,ft)
		-- 将选出的最多等于破坏数量的怪兽组特殊召唤到自己场上（表侧表示）
		Duel.SpecialSummon(rg,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ①效果的target函数：检查对方场上是否存在可无效效果的表侧怪兽并设置操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认对方怪兽区至少存在1只表侧表示且未被无效的效果怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区所有表侧表示且未被无效的效果怪兽
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	-- 设置操作信息：预计无效对方场上这些怪兽的效果
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- ①效果操作：遍历对方场上所有符合条件的表侧怪兽，将其相关连锁及自身效果永久无效化（离场或变里侧时重置）
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时对方怪兽区符合aux.NegateMonsterFilter条件的怪兽组
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	-- 遍历对方场上的每一只目标怪兽
	for tc in aux.Next(g) do
		-- 使与该怪兽有关的已发动连锁无效化（盖放时重置）
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 对方场上的全部表侧表示怪兽的效果无效化。（注册EFFECT_DISABLE）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 对方场上的全部表侧表示怪兽的效果无效化。（注册EFFECT_DISABLE_EFFECT，含RESET_TURN_SET）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- ③效果的发动条件：自身被破坏前位于怪兽区域，且当前为表侧表示（如表侧进入额外卡组或墓地）
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- ③效果的target函数：检查自己灵摆区域是否有空位，若自身在墓地则设置离墓操作信息
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己左右灵摆区域至少有1个空位
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		-- 若这张卡当前位于墓地，设置离开墓地的操作信息（受王家长眠之谷等检测）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	end
end
-- ③效果操作：确认自身仍与连锁保持联系且不受王家长眠之谷阻碍后，将其放置到自己的灵摆区域
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡仍与当前连锁保持联系且通过王家长眠之谷过滤检查
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡以表侧表示直接放置到自己的灵摆区域并立即适用效果
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
