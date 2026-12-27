--極神皇トール
-- 效果：
-- 「极星兽」调整＋调整以外的怪兽2只以上
-- ①：1回合1次，自己主要阶段才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。
-- ②：场上的表侧表示的这张卡被对方破坏送去墓地的回合的结束阶段，从自己墓地把1只「极星兽」调整除外才能发动。这张卡从墓地特殊召唤。
-- ③：这张卡的②的效果特殊召唤成功时才能发动。给与对方800伤害。
function c30604579.initial_effect(c)
	-- 设置同调召唤手续：「极星兽」调整＋调整以外的怪兽2只以上
	aux.AddSynchroProcedure(c,c30604579.tfilter,aux.NonTuner(nil),2)
	c:EnableReviveLimit()
	-- ①：1回合1次，自己主要阶段才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。（【脚本缺陷/YGO307】disop 中创建的 e2（EFFECT_DISABLE_EFFECT）缺少 e2:SetValue(RESET_TURN_SET)，怪兽在连锁中变为里侧表示时，其生成的 EFFECT_DISABLE_CHAIN 不会随里侧化重置）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30604579,0))  --"怪兽效果无效化"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c30604579.distg)
	e1:SetOperation(c30604579.disop)
	c:RegisterEffect(e1)
	-- ②：场上的表侧表示的这张卡被对方破坏送去墓地的（通过监听送墓事件并打标记，记录满足条件的当回合）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetOperation(c30604579.regop)
	c:RegisterEffect(e2)
	-- 回合的结束阶段，从自己墓地把1只「极星兽」调整除外才能发动。这张卡从墓地特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(30604579,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1)
	e3:SetCondition(c30604579.spcon)
	e3:SetCost(c30604579.spcost)
	e3:SetTarget(c30604579.sptg)
	e3:SetOperation(c30604579.spop)
	c:RegisterEffect(e3)
	-- ③：这张卡的②的效果特殊召唤成功时才能发动。给与对方800伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(30604579,2))  --"给与对方800伤害"
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetCondition(c30604579.damcon)
	e4:SetTarget(c30604579.damtg)
	e4:SetOperation(c30604579.damop)
	c:RegisterEffect(e4)
end
-- 同调调整素材筛选：卡名含有「极星兽」或带有可作为极星调整替代效果(61777313)的怪兽
function c30604579.tfilter(c)
	return c:IsSetCard(0x6042) or c:IsHasEffect(61777313)
end
-- ①效果发动检查：对方场上存在至少1只表侧表示怪兽时才能发动
function c30604579.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域是否存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
-- ①效果处理：获取对方场上全部表侧表示怪兽，逐一施加直到回合结束时的效果无效（EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT）
function c30604579.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上全部表侧表示怪兽的卡片组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	local c=e:GetHandler()
	while tc do
		-- 为目标怪兽附加直到回合结束时的 EFFECT_DISABLE（无效化怪兽自身效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 为目标怪兽附加直到回合结束时的 EFFECT_DISABLE_EFFECT（【脚本缺陷/YGO307】漏设 e2:SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 设置单卡效果无效码 EFFECT_DISABLE_EFFECT（【脚本缺陷/YGO307】确认属真缺陷：缺少 e2:SetValue(RESET_TURN_SET)。经核实 ocgcore/processor.cpp:2060-2069 与 :4109-4117，引擎在为受 EFFECT_DISABLE_EFFECT 影响的卡生成 EFFECT_DISABLE_CHAIN 时会执行 reset_flag = RESET_EVENT | deffect->get_value()；漏设 SetValue(RESET_TURN_SET) 会导致 get_value() 返回 0，使该怪兽发动效果后被月之书等翻成里侧表示时，生成的 EFFECT_DISABLE_CHAIN 无法正确重置，已发动效果仍会被错误无效化。应在 e2 初始化处补上 e2:SetValue(RESET_TURN_SET)）
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 送墓持续监听处理：若自身先前处于自己场上表侧表示、被对方玩家破坏送墓，则打上持续至回合结束的标记
function c30604579.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local pos=c:GetPreviousPosition()
	if c:IsReason(REASON_BATTLE) then pos=c:GetBattlePosition() end
	if rp==1-tp and c:IsPreviousControler(tp) and c:IsReason(REASON_DESTROY)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and bit.band(pos,POS_FACEUP)~=0 then
		c:RegisterFlagEffect(30604579,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- ②效果发动条件：自身带有本回合被对方表侧破坏送墓的标记
function c30604579.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(30604579)~=0
end
-- ②效果代价筛选：墓地中可作为代价除外的「极星兽」调整怪兽
function c30604579.cfilter(c)
	return c:IsSetCard(0x6042) and c:IsType(TYPE_TUNER) and c:IsAbleToRemoveAsCost()
end
-- ②效果发动代价：确认墓地存在「极星兽」调整，并选择1只表侧除外
function c30604579.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只可作为代价除外的「极星兽」调整
	if chk==0 then return Duel.IsExistingMatchingCard(c30604579.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示自己选择要作为代价除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只「极星兽」调整怪兽
	local g=Duel.SelectMatchingCard(tp,c30604579.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的「极星兽」调整以表侧表示作为代价除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果发动检查：自己怪兽区有空位且自身可被特殊召唤
function c30604579.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤操作信息：预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果处理：若自身与该效果仍有关联，则以特殊召唤方式(SUMMON_VALUE_SELF)从墓地特殊召唤至自己场上
function c30604579.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以 SUMMON_VALUE_SELF 召唤值特殊召唤至自己场上，供③效果判定来源
		Duel.SpecialSummon(e:GetHandler(),SUMMON_VALUE_SELF,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果发动条件：自身是通过②效果（SUMMON_VALUE_SELF）特殊召唤成功的
function c30604579.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- ③效果发动检查与信息登记：设定伤害对象玩家为对方、数值为800，并登记伤害操作信息
function c30604579.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的对象玩家为对方
	Duel.SetTargetPlayer(1-tp)
	-- 设置当前连锁的对象参数为伤害值 800
	Duel.SetTargetParam(800)
	-- 设置伤害操作信息：预计给与对方800效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
-- ③效果处理：读取对象玩家与伤害值并给与对方800效果伤害
function c30604579.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁登记的对象玩家与伤害数值参数
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害形式给与对方玩家 800 伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
