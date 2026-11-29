--死の世界の支配者－ダーク・ネクロフィア
local s,id,o=GetID()
-- 卡片初始化函数，注册特殊召唤限制 e1、手卡特召起动效果 e2 以及被破坏后回收自身并夺取控制权兼烧血的效果 e3。
function s.initial_effect(c)
	-- 这张卡用卡的效果才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	-- ①：自己墓地有恶魔族·不死族怪兽3只以上存在的场合才能发动。这张卡从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ②：场上的表侧表示的这张卡被破坏的场合才能发动。这张卡加入手卡。那之后，选对方场上1只怪兽直到结束阶段得到控制权。那之后，可以得到那个控制权的怪兽攻击力一半数值的伤害（小数点后向上取整）给与对方。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_CONTROL+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.thccon)
	e3:SetTarget(s.thctg)
	e3:SetOperation(s.thcop)
	c:RegisterEffect(e3)
end
-- 特殊召唤条件限制函数，要求特殊召唤来源效果必须是包含发动/触发行动类型的卡片效果。
function s.splimit(e,se,sp,st)
	return se:IsHasType(EFFECT_TYPE_ACTIONS)
end
-- 效果 e2 的发动条件函数，检查自己墓地是否存在至少3只恶魔族或不死族怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地是否有至少3只种族包含恶魔族或不死族的怪兽。
	return Duel.IsExistingMatchingCard(Card.IsRace,tp,LOCATION_GRAVE,0,3,nil,RACE_FIEND+RACE_ZOMBIE)
end
-- 效果 e2 的目标检查函数，确认怪兽区有空位、自身可被特召并登记特殊召唤信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息，声明将特殊召唤手卡的这张卡。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果 e2 的处理函数，确认仍与连锁相关后将这张卡以表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果 e3 的发动条件函数，确认这张卡破坏前位于场上且当前为表侧状态。
function s.thccon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsFaceup()
end
-- 过滤函数，筛选控制权可以被改变的怪兽。
function s.tgfilter(c)
	return c:IsControlerCanBeChanged()
end
-- 效果 e3 的目标检查函数，确认自身可回手且对方场上有可改变控制权的怪兽。
function s.thctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand()
		-- 检查对方怪兽区是否存在可改变控制权的怪兽。
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 设置操作信息，声明将把这张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
	-- 设置操作信息，声明将改变对方场上1只怪兽的控制权。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,1-tp,LOCATION_MZONE)
end
-- 效果 e3 的处理函数，将这张卡回收至手卡，随后夺取对方1只怪兽的控制权直到结束阶段，并可选择给予对方其攻击力一半的伤害。
function s.thcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前连锁相关且不受王家长眠之谷效果限制。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡以效果原因加入原本持有者的手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家公开确认加入手卡的这张卡。
		Duel.ConfirmCards(1-tp,c)
		if c:IsLocation(LOCATION_HAND) then
			-- 向自己发送提示消息，提示选择要改变控制权的怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
			-- 从对方怪兽区选择1只可改变控制权的怪兽。
			local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,0,LOCATION_MZONE,1,1,nil)
			local tc=g:GetFirst()
			if tc then
				-- 为选中的怪兽播放被选为目标的动画提示。
				Duel.HintSelection(g)
				-- 尝试夺取该怪兽控制权至结束阶段，并在成功后检查其是否表侧表示且攻击力不为0。
				if Duel.GetControl(tc,tp,PHASE_END,1)~=0 and tc:IsFaceup() and not tc:IsAttack(0)
					-- 询问发动方玩家是否要执行后续的给予伤害效果。
					and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
					-- 插入效果中断，使夺取控制权与给予效果伤害视为不同时处理。
					Duel.BreakEffect()
					-- 给与对方玩家该怪兽当前攻击力一半（向上取整）数值的效果伤害。
					Duel.Damage(1-tp,math.ceil(tc:GetAttack()/2),REASON_EFFECT)
				end
			end
		end
	end
end
