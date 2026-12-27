--TG グレイヴ・ブラスター
-- 效果：
-- 同调怪兽调整＋调整以外的同调怪兽2只以上
-- 这张卡不用同调召唤不能特殊召唤。
-- ①：自己·对方回合，以从额外卡组特殊召唤的场上1只怪兽为对象才能发动（这个效果在1回合中可以使用最多有作为这张卡的同调素材的除调整以外的同调怪兽数量的次数）。那只怪兽除外。
-- ②：1回合1次，怪兽被表侧除外的场合，以那之内的1只为对象才能发动。那只怪兽无视召唤条件在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡片「科技属 长柄刀爆破炮手」：设置复苏限制、同调召唤手续（注意此处存在 YGO318 缺陷）、①只能同调召唤的限制效果、②自由时点取对象除外效果（受③素材检查调整每回合可用次数）、以及④表侧除外场合取对象无视召唤条件特殊召唤的效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置同调召唤手续：1只同调怪兽调整+2只以上调整以外的同调怪兽。【缺陷 YGO318】素材过滤使用了 Card.IsType，而 ocgcore 的 card::get_synchro_type() 会对魔陷区中的怪兽卡返回原始 data.type，Card.IsType 调用的 get_type() 则会将其视作魔陷导致无法匹配 TYPE_SYNCHRO；应改用素材专用接口 Card.IsSynchroType（包括调整和非调整两处过滤）。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_SYNCHRO),aux.NonTuner(Card.IsType,TYPE_SYNCHRO),2)
	-- 这张卡不用同调召唤不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	-- 限定该卡只能以同调召唤的方式进行特殊召唤（SUMMON_TYPE_SYNCHRO），对应卡文“这张卡不用同调召唤不能特殊召唤”。
	e1:SetValue(aux.synlimit)
	c:RegisterEffect(e1)
	-- ①：自己·对方回合，以从额外卡组特殊召唤的场上1只怪兽为对象才能发动（这个效果在1回合中可以使用最多有作为这张卡的同调素材的除调整以外的同调怪兽数量的次数）。那只怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	-- 注册同调素材检查效果（EFFECT_MATERIAL_CHECK），用于在同调召唤成功时统计作为同调素材的非调整同调怪兽数量并动态修改 e2 的每回合可用次数上限。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetLabelObject(e2)
	e3:SetValue(s.matchk)
	c:RegisterEffect(e3)
	-- 为本卡注册合并延迟事件监听（EVENT_REMOVE），将同一连锁内发生的多个除外事件合并为一次自定义触发，避免同一连锁内多次触发②效果。
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_REMOVE)
	-- ②：1回合1次，怪兽被表侧除外的场合，以那之内的1只为对象才能发动。那只怪兽无视召唤条件在自己场上特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(custom_code)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- ①效果的发动条件：检查自身是否是通过同调召唤出场的（只有同调召唤出场的场合才能确定素材数量并发射①效果）。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的取对象过滤函数：检查目标怪兽是否是从额外卡组特殊召唤出来的且可以被除外。
function s.filter(c)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsAbleToRemove()
end
-- ①效果的取对象与发动检查函数：检查场上是否存在满足条件的目标怪兽，提示并选择1只作为对象，同时登记除外操作信息。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 检查场上是否存在至少1只满足 s.filter 条件且可成为效果对象的怪兽，以决定①效果能否发动。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向操作玩家发送提示信息，引导选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从双方怪兽区域选择1只满足 s.filter 条件的怪兽作为①效果的对象。
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的除外操作信息（CATEGORY_REMOVE），目标为所选的1只怪兽 g，供其他连锁检测效果使用。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ①效果的处理函数：获取对象怪兽，若仍与本效果有联系则将其表侧除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果发动时所选择的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽 tc 仍与本效果保持联系，则以效果原因将其表侧表示除外。
	if tc:IsRelateToEffect(e) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end
end
-- 同调素材检查回调：通过 LabelObject 取得 e2，统计本次同调素材中属于同调怪兽的卡片数量并减1（扣除1只同调调整怪兽，得出非调整同调怪兽数量；若小于0则归零），再将其设为 e2 的每回合可用次数上限。
function s.matchk(e,c)
	local ef=e:GetLabelObject()
	local ct=c:GetMaterial():FilterCount(Card.IsType,nil,TYPE_SYNCHRO)-1
	if ct<0 then ct=0 end
	ef:SetCountLimit(ct)
end
-- ②效果的目标过滤函数：检查被除外的卡片是否为怪兽、处于表侧表示、可成为本效果对象，且可在无视召唤条件（nocheck=true、不无视苏生限制 nolimit=false）的情况下特殊召唤到己方场上。
function s.sfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsCanBeEffectTarget(e)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ②效果的取对象与发动检查函数：从本次合并事件组 eg 中筛选满足 s.sfilter 的怪兽，检查己方怪兽区是否有空位且存在候选，引导选择1只并设置为对象，登记特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=eg:Filter(s.sfilter,nil,e,tp)
	if chkc then return g:IsContains(chkc) end
	-- 检查己方主要/额外怪兽区域是否有至少1个空位，且事件组 eg 中至少存在1只满足条件的被表侧除外怪兽。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and #g>0 end
	-- 向操作玩家发送提示信息，引导选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=g:Select(tp,1,1,nil)
	-- 将玩家选中的1只怪兽 sg 设置为当前连锁的对象。
	Duel.SetTargetCard(sg)
	-- 登记当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），目标为所选的1只怪兽 sg。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,sg,1,0,0)
end
-- ②效果的处理函数：获取对象怪兽，若仍与本效果有联系则在自己场上表侧表示无视召唤条件特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时所选择的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽 tc 仍与本效果保持联系，则以表侧表示、无视召唤条件（但仍受苏生限制）特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP) end
end
