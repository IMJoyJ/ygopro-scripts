--千年の血族
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己因战斗·效果受到1000以上的伤害时才能发动。这张卡从手卡特殊召唤。
-- ②：以对方墓地1只攻击力是?以外的怪兽为对象才能发动。对方可以从卡组选1只攻击力是?以外的怪兽。没选的场合或者作为对象的怪兽攻击力更高的场合，作为对象的怪兽在自己场上特殊召唤。选的怪兽回到卡组。那以外的场合，对方把选的怪兽加入手卡。
function c5130393.initial_effect(c)
	-- ①：自己因战斗·效果受到1000以上的伤害时才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5130393,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_DAMAGE)
	e1:SetCountLimit(1,5130393)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCondition(c5130393.spcon)
	e1:SetTarget(c5130393.sptg)
	e1:SetOperation(c5130393.spop)
	c:RegisterEffect(e1)
	-- ②：以对方墓地1只攻击力是?以外的怪兽为对象才能发动。对方可以从卡组选1只攻击力是?以外的怪兽。没选的场合或者作为对象的怪兽攻击力更高的场合，作为对象的怪兽在自己场上特殊召唤。选的怪兽回到卡组。那以外的场合，对方把选的怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(5130393,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,5130394)
	e2:SetTarget(c5130393.tdtg)
	e2:SetOperation(c5130393.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件检查：确认受到伤害的玩家是自己、伤害值在1000以上，且伤害原因是战斗或效果。
function c5130393.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>=1000 and bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- ①效果的发动检查：确认自己怪兽区有空位且手卡的这张卡可以被特殊召唤。
function c5130393.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记本效果包含将手卡的这张卡特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理：若这张卡仍与效果保持联系，则将其从手卡表侧表示特殊召唤。
function c5130393.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤②效果的墓地取对象目标：攻击力不是「?」（即卡面攻击力>=0）且可被己方特殊召唤的怪兽。
function c5130393.filter(c,e,tp)
	return c:GetTextAttack()>=0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤②效果对方可从卡组选择的怪兽：攻击力不是「?」、为怪兽卡且可被对方加入手卡的卡。
function c5130393.thfilter(c,p)
	return c:GetTextAttack()>=0 and c:IsType(TYPE_MONSTER) and c:IsAbleToHand(p)
end
-- ②效果的对象检查与选择：确认自己怪兽区有空位且对方墓地存在合法对象，选择1只对方墓地怪兽作为对象并登记特殊召唤操作信息。
function c5130393.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：当发生变更效果对象的场合，校验新对象是否在墓地且符合过滤条件。注：静态分析提示(YGO304)此处缺少 chkc:IsControler(1-tp) 单侧控制者限定，与同函数 chk==0 中限定对方墓地不一致；目前 OCG 暂无将非场上对象转移至自己墓地的卡，属低风险防御性建议，补充 chkc:IsControler(1-tp) 可保持逻辑严密。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c5130393.filter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认对方墓地至少存在1只满足条件的可作为对象的怪兽。
		and Duel.IsExistingTarget(c5130393.filter,tp,0,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向己方玩家发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方玩家选择对方墓地1只满足条件的怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,c5130393.filter,tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
	-- 向引擎登记本效果包含将目标怪兽特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义②效果的处理：对方决定是否从卡组选1只攻击力非「?」的怪兽并展示；若未选或卡组所选怪兽攻击力低于对象怪兽，则洗回卡组并在自己场上特召对象怪兽，否则对方将所选怪兽加入手卡。
function c5130393.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时指定的墓地目标怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local vc=tc:GetTextAttack()
	local sel=1
	-- 获取对方卡组中所有可被选择并加入手卡的攻击力非「?」的怪兽卡片组。
	local g=Duel.GetMatchingGroup(c5130393.thfilter,tp,0,LOCATION_DECK,nil,1-tp)
	-- 向对方玩家发送是否从卡组选1只怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(5130393,2))  --"是否从卡组选1只怪兽？"
	if g:GetCount()>0 then
		-- 当对方卡组有可选怪兽时，让对方选择“是”或“否”。
		sel=Duel.SelectOption(1-tp,1213,1214)
	else
		-- 当对方卡组没有可选怪兽时，只提供“否”选项供对方确认。
		sel=Duel.SelectOption(1-tp,1214)+1
	end
	if sel==0 then
		-- 向对方玩家发送选择给己方确认的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		-- 让对方从自己卡组选择1只满足条件的怪兽。
		local sg=Duel.SelectMatchingCard(1-tp,c5130393.thfilter,tp,0,LOCATION_DECK,1,1,nil,1-tp)
		-- 将对方选出的怪兽展示给己方玩家确认。
		Duel.ConfirmCards(tp,sg)
		if sg:GetFirst():GetTextAttack()<vc then
			-- 将对方卡组洗切（对应所选怪兽留在/回到卡组的处理）。
			Duel.ShuffleDeck(1-tp)
			-- 将作为对象的对方墓地怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		else
			-- 对方将选出的怪兽以效果原因加入自己手卡。
			Duel.SendtoHand(sg,nil,REASON_EFFECT,1-tp)
			-- 将加入手卡的怪兽再次给对方（即获得方）确认。
			Duel.ConfirmCards(1-tp,sg)
		end
	else
		-- 在对方未从卡组选择怪兽的场合，将作为对象的对方墓地怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
