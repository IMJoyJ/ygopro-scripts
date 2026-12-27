--コズミック・クェーサー・ドラゴン
-- 效果：
-- 同调怪兽调整＋调整以外的同调怪兽2只以上
-- 这张卡用以上记的卡为同调素材的同调召唤才能从额外卡组特殊召唤。
-- ①：1回合1次，以最多有作为这张卡的同调素材的怪兽数量＋1张的场上的表侧表示卡为对象才能发动（这个效果的发动和效果不会被无效化）。那些卡的效果无效。
-- ②：自己·对方回合，把同调召唤的这张卡除外才能发动。以调整以外的同调怪兽2只以上为素材的1只龙族同调怪兽当作同调召唤从额外卡组特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册同调召唤手续、①无效效果、素材数量记录及②自身除外并当作同调召唤的效果。（静态分析 YGO251 提示缺少 RACE_DRAGON 属误报/合法惯用法：s.spfilter 通过自定义标记 c.cosmic_quasar_dragon_summon 委托识别符合条件的龙族同调怪兽，无需直接出现 RACE_DRAGON。）
function s.initial_effect(c)
	-- 设置同调召唤手续：同调怪兽调整＋调整以外的同调怪兽2只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSynchroType,TYPE_SYNCHRO),aux.NonTuner(Card.IsSynchroType,TYPE_SYNCHRO),2)
	c:EnableReviveLimit()
	-- 这张卡用以上记的卡为同调素材的同调召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetValue(s.synlimit)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以最多有作为这张卡的同调素材的怪兽数量＋1张的场上的表侧表示卡为对象才能发动（这个效果的发动和效果不会被无效化）。那些卡的效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"场上的卡效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CANNOT_INACTIVATE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- 辅助效果：在同调召唤时记录「作为这张卡的同调素材的怪兽数量＋1」供①效果使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetValue(s.valcheck)
	c:RegisterEffect(e3)
	-- ②：自己·对方回合，把同调召唤的这张卡除外才能发动。以调整以外的同调怪兽2只以上为素材的1只龙族同调怪兽当作同调召唤从额外卡组特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetDescription(aux.Stringid(id,1))  --"这张卡除外并同调召唤"
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCost(s.spcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
s.material_type=TYPE_SYNCHRO
-- 限制只能通过无其他效果介入的正规同调召唤（SUMMON_TYPE_SYNCHRO 且 se 为 nil）从额外卡组特殊召唤
function s.synlimit(e,se,sp,st)
	return st&SUMMON_TYPE_SYNCHRO==SUMMON_TYPE_SYNCHRO and not se
end
-- ①效果的取对象与发动合法性检查：读取同调素材数+1作为最大对象数（无标记时默认1），选择场上表侧表示可无效的卡
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local ct=1
	if c:GetFlagEffectLabel(id) then ct=c:GetFlagEffectLabel(id) end
	-- 校验已选对象 chkc 是否在场上且符合可被无效化效果的条件（aux.NegateAnyFilter）
	if chkc then return chkc:IsOnField() and aux.NegateAnyFilter(chkc) end
	-- 发动前检查场上是否存在至少1张可被无效化效果的表侧表示卡
	if chk==0 then return Duel.IsExistingTarget(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向玩家显示「请选择要无效的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家在双方场上选择1至 ct 张可无效的表侧表示卡作为连锁对象
	local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
	-- 声明本次连锁将执行无效效果（CATEGORY_DISABLE）操作，涉及对象组 g
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,ct,0,0)
end
-- ①效果的处理函数：遍历仍与本连锁有联系的对象卡，逐一赋予效果无效（含陷阱怪兽效果无效）至离场或变为里侧
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前仍与本连锁保持联系的所有对象卡组
	local dg=Duel.GetTargetsRelateToChain()
	local tc=dg:GetFirst()
	while tc do
		-- 使与对象卡 tc 相关的连锁效果无效化，直至其变为里侧或连锁结束
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那些卡的效果无效（赋予单卡 EFFECT_DISABLE，且该无效效果自身不会被无效）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那些卡的效果无效（赋予单卡 EFFECT_DISABLE_EFFECT，重置标记为 RESET_TURN_SET，不会被无效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 那些卡的效果无效（若对象为陷阱怪兽，追加 EFFECT_DISABLE_TRAPMONSTER 使陷阱怪兽效果也无效）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
		tc=dg:GetNext()
	end
end
-- 同调素材检查回调：为自身注册标记效果保存「同调素材数量＋1」（数值保留至离场，不随上场重置）
function s.valcheck(e,c)
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD,0,1,c:GetMaterialCount()+1)
end
-- ②效果的代价函数：确认自身是同调召唤出场的怪兽，并将自身表侧除外作为发动代价
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
		-- 检查自身是否能作为代价表侧除外
		and aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,0) end
	-- 执行代价：将自身从怪兽区表侧除外
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,1)
end
-- ②效果的过滤函数：筛选带 cosmic_quasar_dragon_summon 标记、能被当作同调召唤且有可用额外怪兽区格子的怪兽
function s.spfilter(c,e,tp,ec)
	return c.cosmic_quasar_dragon_summon and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查将自身离场（ec）腾出格子后，自己额外卡组特殊召唤该怪兽 c 是否仍有可用区域
		and Duel.GetLocationCountFromEx(tp,tp,ec,c)>0
end
-- ②效果的发动合法性检查：校验必用同调素材限制并确认额外卡组存在符合条件的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否受到「必须作为同调素材」等效果限制（EFFECT_MUST_BE_SMATERIAL）
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查额外卡组是否存在至少1只满足 s.spfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 声明本次连锁将从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理函数：从额外卡组选择1只符合条件的龙族同调怪兽，当作同调召唤特殊召唤并完成正规召唤程序
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查玩家是否受到必用同调素材效果限制，不满足则终止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 向玩家显示「请选择要特殊召唤的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从额外卡组选择1只满足 s.spfilter 条件的怪兽（此时自身已除外，位置参数传 nil）
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil):GetFirst()
	if tc then
		tc:SetMaterial(nil)
		-- 将该怪兽以表侧表示当作同调召唤特殊召唤（随后调用 CompleteProcedure 标记完成正规召唤手续）
		if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
			tc:CompleteProcedure()
		end
	end
end
