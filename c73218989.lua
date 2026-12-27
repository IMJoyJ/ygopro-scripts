--ブラックフェザー・アサルト・ドラゴン
-- 效果：
-- 同调怪兽调整＋调整以外的怪兽1只以上
-- 这张卡用同调召唤以及以下方法才能特殊召唤。
-- ●从自己的场上（表侧表示）·墓地把同调怪兽调整1只和「黑翼龙」1只除外的场合可以从额外卡组特殊召唤。
-- ①：每次对方把怪兽的效果发动，给这张卡放置1个黑羽指示物，给与对方700伤害。
-- ②：对方回合，把有黑羽指示物4个以上放置的这张卡解放才能发动。场上的卡全部破坏。
function c73218989.initial_effect(c)
	-- 注册卡名关联：记录本卡文本中记载了「黑翼龙」（9012916）。
	aux.AddCodeList(c,9012916)
	c:EnableCounterPermit(0x10)
	-- 同调召唤手续：同调怪兽调整＋调整以外的怪兽1只以上。【真实缺陷/YGO318】：素材1的过滤函数误用了Card.IsType(TYPE_SYNCHRO)，应改用同调素材专用接口Card.IsSynchroType；否则当同调怪兽被当作魔陷卡放置在魔法与陷阱区域且可作为同调素材时，Card.IsType无法正确匹配其怪兽类型。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_SYNCHRO),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这张卡用同调召唤以及以下方法才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 限制常规特殊召唤方式必须为同调召唤（SUMMON_TYPE_SYNCHRO）。
	e1:SetValue(aux.synlimit)
	c:RegisterEffect(e1)
	-- ●从自己的场上（表侧表示）·墓地把同调怪兽调整1只和「黑翼龙」1只除外的场合可以从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(73218989,0))  --"把「黑翼龙」除外特殊召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetCondition(c73218989.spcon)
	e2:SetTarget(c73218989.sptg)
	e2:SetOperation(c73218989.spop)
	c:RegisterEffect(e2)
	-- ①：每次对方把怪兽的效果发动，（在对方怪兽效果连锁处理时登记标记以衔接后续效果）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetOperation(c73218989.regop)
	c:RegisterEffect(e3)
	-- ①：（继续处理）给这张卡放置1个黑羽指示物，给与对方700伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAIN_SOLVED)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c73218989.damcon)
	e4:SetOperation(c73218989.damop)
	c:RegisterEffect(e4)
	-- ②：对方回合，把有黑羽指示物4个以上放置的这张卡解放才能发动。场上的卡全部破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(73218989,1))
	e5:SetCategory(CATEGORY_DESTROY)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetRange(LOCATION_MZONE)
	e5:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e5:SetCondition(c73218989.descon)
	e5:SetCost(c73218989.descost)
	e5:SetTarget(c73218989.destg)
	e5:SetOperation(c73218989.desop)
	c:RegisterEffect(e5)
end
c73218989.material_type=TYPE_SYNCHRO
c73218989.mentioned_counter={
	[0x10]=true,
}
-- 特殊召唤手续素材初筛：必须为表侧表示的卡（场上表侧或墓地）且能作为Cost除外。
function c73218989.mfilter(c)
	return c:IsFaceupEx() and c:IsAbleToRemoveAsCost()
end
-- 素材1条件：同调怪兽调整（非同调召唤手续本身，用于除外特召手续）。
function c73218989.mfilter1(c)
	return c:IsType(TYPE_TUNER) and c:IsType(TYPE_SYNCHRO) and c:IsType(TYPE_MONSTER)
end
-- 素材2条件：卡名为「黑翼龙」（9012916）。
function c73218989.mfilter2(c)
	return c:IsCode(9012916)
end
-- 组合校验函数：检查选出的2张卡离场后是否有足够的额外怪兽区空位，且恰好由1只同调怪兽调整与1只「黑翼龙」组成。
function c73218989.fselect(g,c,tp)
	-- 确保这2张卡除外后有可用位置从额外卡组特召此卡，并用aux.gffcheck验证素材组合。
	return Duel.GetLocationCountFromEx(tp,tp,g,c)>0 and aux.gffcheck(g,c73218989.mfilter1,nil,c73218989.mfilter2,nil)
end
-- 除外特殊召唤手续的成立条件检查。
function c73218989.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己场上及墓地满足除外初筛条件的候选卡组。
	local g=Duel.GetMatchingGroup(c73218989.mfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
	return g:CheckSubGroup(c73218989.fselect,2,2,c,tp)
end
-- 除外特殊召唤手续的素材选择（目标）函数。
function c73218989.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上及墓地满足除外初筛条件的候选卡组。
	local g=Duel.GetMatchingGroup(c73218989.mfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
	-- 提示自己选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:SelectSubGroup(tp,c73218989.fselect,true,2,2,c,tp)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 除外特殊召唤手续的处理函数：除外所选素材并清理临时卡片组。
function c73218989.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选中的2张素材卡以表侧表示除外（原因为REASON_SPSUMMON）。
	Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 连锁发动时记录标记：若对方发动了怪兽效果，则在当前连锁内给自身登记标记。
function c73218989.regop(e,tp,eg,ep,ev,re,r,rp)
	if rp==1-tp and re:IsActiveType(TYPE_MONSTER) then
		e:GetHandler():RegisterFlagEffect(73218989,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_CHAIN,0,1)
	end
end
-- ①效果的触发条件：确认效果由对方发动、对方LP大于0、自身带有该连锁的标记且触发效果为怪兽效果。
function c73218989.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查对方LP是否大于0、自身标记存在以及连锁效果类型为怪兽效果。
	return ep~=tp and Duel.GetLP(1-tp)>0 and c:GetFlagEffect(73218989)~=0 and re:IsActiveType(TYPE_MONSTER)
end
-- ①效果的处理函数：给自身放置1个黑羽指示物，并给对方700效果伤害。
function c73218989.damop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x10,1)
	-- 以效果原因给予对方700点伤害。
	Duel.Damage(1-tp,700,REASON_EFFECT)
end
-- ②效果的发动条件：处于对方回合且自身未被战斗破坏。
function c73218989.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家为对方，且这张卡未处于被战斗破坏的状态。
	return Duel.GetTurnPlayer()==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
-- ②效果的发动代价：把有黑羽指示物4个以上放置的这张卡解放。
function c73218989.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() and c:GetCounter(0x10)>=4 end
	-- 将自身作为发动代价解放。
	Duel.Release(c,REASON_COST)
end
-- ②效果的目标检查与操作信息设置：检查场上除自身外是否存在其他卡，并登记破坏场上全部卡的信息。
function c73218989.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动检查：确认场上至少存在1张自身以外的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c) end
	-- 获取场上所有的卡。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 设置操作信息：预计破坏场上所有的卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：将场上所有的卡破坏。
function c73218989.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次获取结算时场上所有的卡。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()>0 then
		-- 将获取到的场上所有卡以效果原因破坏。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
