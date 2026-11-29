--鬼神童鵄 タマヨリ
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤·特殊召唤成功时从卡组特殊召唤并可盖放怪兽的诱发效果(e1/e2)，以及在墓地代替己方卡被效果破坏的永续效果(e3)
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把调整以外的1只「艮神鬼」怪兽守备表示特殊召唤。那之后，可以选自己场上1只表侧表示怪兽变成里侧守备表示。这个效果发动后，直到回合结束时自己同调召唤的场合，必须把1星调整作为同调素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET+CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：自己场上的表侧表示的「艮神鬼」卡或里侧表示的卡被效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.reptg)
	e3:SetValue(s.repval)
	e3:SetOperation(s.repop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判断是否为可在自己场上表侧守备表示特殊召唤的非调整「艮神鬼」怪兽
function s.spfilter(c,e,tp)
	return not c:IsType(TYPE_TUNER) and c:IsSetCard(0x1e4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- e1/e2的效果对象检查：确认自己怪兽区有空位且卡组存在可特殊召唤的非调整「艮神鬼」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件时确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在满足s.spfilter条件的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息：将从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 过滤函数：判断是否为可以变为里侧守备表示的表侧表示怪兽
function s.posfilter(c,e,tp)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- e1/e2的效果处理：从卡组特殊召唤非调整「艮神鬼」怪兽，之后可选将自己场上1只表侧怪兽变为里侧守备表示，并附加回合结束前同调召唤需包含1星调整的限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次检查自己怪兽区域是否有空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向玩家发送提示：选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己卡组选择1只满足s.spfilter条件的怪兽
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		-- 确认已选卡并成功以表侧守备表示特殊召唤到自己场上
		if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 then
			-- 检查自己场上是否存在可变为里侧表示的表侧怪兽，并询问玩家是否改变其表示形式
			if Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 向玩家发送提示：选择要改变表示形式的怪兽
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
				-- 让玩家从自己场上选择1只满足s.posfilter条件的怪兽
				local sg=Duel.SelectMatchingCard(tp,s.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
				if sg:GetCount()>0 then
					-- 插入效果处理断点，使特殊召唤与改变表示形式视为不同时处理
					Duel.BreakEffect()
					-- 显示所选怪兽被选为对象的动画提示
					Duel.HintSelection(sg)
					-- 将选中的怪兽变为里侧守备表示
					Duel.ChangePosition(sg,POS_FACEDOWN_DEFENSE)
				end
			end
		end
	end
	-- 注册同调素材限制：直到回合结束时自己进行同调召唤必须使用满足s.tlmfilter条件的怪兽作为素材
	aux.RegisterSynchroMaterialRequire(c,tp,s.tlmfilter,RESET_PHASE+PHASE_END)
end
-- 过滤函数：判断是否为1星的调整怪兽
function s.tlmfilter(c)
	return c:IsLevel(1) and c:IsType(TYPE_TUNER)
end
-- 过滤函数：判断是否为自己场上因效果即将破坏且非已被代替破坏的表侧表示「艮神鬼」卡或里侧表示的卡
function s.repfilter(c,tp)
	return (c:IsFaceup() and c:IsSetCard(0x1e4) or c:IsFacedown())
		and c:IsOnField() and c:IsControler(tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- e3的破坏代替目标函数：检查本卡能否除外及受影响卡组中是否有符合条件的卡，并询问玩家是否适用代替破坏
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	-- 询问控制者是否发动墓地中本卡的代替破坏效果
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- e3的代替适用判定：返回传入卡片c是否满足控制者的代替破坏条件
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
-- e3的代替破坏操作：将墓地的本卡表侧表示除外
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地的本卡以表侧表示因效果除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
