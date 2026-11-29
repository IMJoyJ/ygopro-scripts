--機械龍－リボルバー・ドラゴン
local s,id,o=GetID()
-- 初始化卡片效果：注册免解放通常召唤手续e1、起动检索效果e2、送墓记录效果e3以及墓地二速特召破坏效果e4。
function s.initial_effect(c)
	-- ①：自己场上没有怪兽存在的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(s.ntcon)
	c:RegisterEffect(e1)
	-- ②：这个卡名的②效果1回合只能使用1次。自己主要阶段才能发动。从卡组把这张卡名以外的1只机械族·暗属性怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- 记录这张卡从场上送去墓地的回合状态（用于判断③效果能否在墓地发动）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(s.regcon)
	e3:SetOperation(s.regop)
	c:RegisterEffect(e3)
	-- ③：这个卡名的③效果1回合只能使用1次。自己·对方的战斗阶段，这张卡在墓地存在、是这张卡从场上送去墓地的回合的场合才能发动。这张卡特殊召唤。那之后，进行3次投掷硬币，可以选最多有出现正面的数量的场上的怪兽破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_COIN)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o)
	e4:SetHintTiming(TIMING_BATTLE_START+TIMING_BATTLE_END)
	e4:SetCondition(s.spcon)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- 免解放通常召唤条件函数：检查当前无需祭品（minc==0）、此卡等级5以上且自己怪兽区无怪兽并有空位。
function s.ntcon(e,c,minc)
	if c==nil then return true end
	return minc==0 and c:IsLevelAbove(5)
		-- 检查自己怪兽区当前存在的卡片数量是否为0（空场）。
		and Duel.GetFieldGroupCount(c:GetControler(),LOCATION_MZONE,0)==0
		-- 检查自己怪兽区是否有可用的空余格子。
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 检索目标过滤函数：筛选卡组中非本卡名的机械族·暗属性且可加入手卡的怪兽。
function s.thfilter(c)
	return not c:IsCode(id) and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToHand()
end
-- 效果e2目标检测与信息设置函数：确认卡组中有满足条件的怪兽并登记检索操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查己方卡组中是否存在至少1张满足s.thfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向引擎登记从自己卡组将1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果e2处理函数：让玩家从卡组选择1只满足条件的机械族·暗属性怪兽加入手卡并向对方展示。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择要加入手卡的卡片的界面提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己卡组选择1张满足s.thfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 以效果原因将选中的怪兽加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开展示加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 登记标识的前置条件函数：判断此卡送去墓地前是否位于场上。
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- 登记标识的处理函数：为此卡自身注册持续至本回合结束的本卡ID标识。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 效果e4发动条件函数：判断此卡是否带有本回合从场上送墓的标识，且当前处于战斗阶段。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查此卡的本卡ID标识数量大于0（本回合从场上送墓）且当前为战斗阶段。
	return e:GetHandler():GetFlagEffect(id)>0 and Duel.IsBattlePhase()
end
-- 效果e4目标检测与信息设置函数：确认己方怪兽区有空位且此卡可被正常特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查己方怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记将此卡特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 向引擎登记玩家tp投掷3次硬币的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,3)
end
-- 效果e4处理函数：将此卡从墓地特殊召唤后投3次硬币，若有正面则可选择破坏最多正面次数的场上怪兽。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 校验此卡是否仍与当前连锁相关联，且不受王家长眠之谷的墓地限制影响。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c)
		-- 以表侧表示将此卡从墓地特殊召唤到自己场上，并判断是否召唤成功。
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 让玩家tp投掷3次硬币，并将3次结果依次存入c1、c2、c3。
		local c1,c2,c3=Duel.TossCoin(tp,3)
		local ct=c1+c2+c3
		-- 检查正面次数ct是否大于0，且双方怪兽区至少存在1只怪兽。
		if ct>0 and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
			-- 询问玩家tp是否要选择破坏场上的怪兽。
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			-- 向玩家tp发送选择要破坏的卡片的界面提示。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			-- 让玩家tp从双方场上怪兽区选择1至ct（正面次数）只怪兽。
			local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,ct,nil)
			if g:GetCount()>0 then
				-- 插入效果处理断点，使特殊召唤与之后的破坏处理视为不同时处理。
				Duel.BreakEffect()
				-- 为选中的待破坏卡片组g播放被选中的提示动画。
				Duel.HintSelection(g)
				-- 以效果原因破坏卡片组g中的怪兽。
				Duel.Destroy(g,REASON_EFFECT)
			end
		end
	end
end
