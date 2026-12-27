--BF－マイン
-- 效果：
-- 盖放的这张卡被对方的效果破坏时，自己场上有名字带有「黑羽」的怪兽表侧表示存在的场合，给与对方基本分1000分伤害，自己从卡组抽1张卡。
function c43906884.initial_effect(c)
	-- 盖放的这张卡被对方的效果破坏时，自己场上有名字带有「黑羽」的怪兽表侧表示存在的场合，给与对方基本分1000分伤害，自己从卡组抽1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43906884,0))  --"伤害和抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_PLAYER_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c43906884.con)
	e1:SetTarget(c43906884.tg)
	e1:SetOperation(c43906884.op)
	c:RegisterEffect(e1)
end
-- 黑羽筛选函数：筛选表侧表示且卡名带有「黑羽」(0x33)字段的卡
function c43906884.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x33)
end
-- 发动条件函数：判断是否因对方效果被破坏送去墓地、此前为场上里侧表示，且自己怪兽区存在表侧「黑羽」怪兽
function c43906884.con(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,0x41)==0x41 and rp==1-tp
		and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
		and e:GetHandler():IsPreviousPosition(POS_FACEDOWN)
		-- 检查自己怪兽区是否存在至少1只表侧表示的「黑羽」怪兽
		and Duel.IsExistingMatchingCard(c43906884.filter,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果目标函数：必发效果始终返回true，同时设置效果伤害和抽卡的操作信息
function c43906884.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的效果伤害操作信息（对象为对方玩家，伤害值为1000）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
	-- 设置当前连锁的抽卡操作信息（对象为自己，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数：处理时再次确认自己怪兽区存在表侧「黑羽」怪兽后，给予对方1000伤害并抽1张卡
function c43906884.op(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新检查自己怪兽区是否仍有表侧表示的「黑羽」怪兽，若无则不处理直接结束
	if not Duel.IsExistingMatchingCard(c43906884.filter,tp,LOCATION_MZONE,0,1,nil) then return end
	-- 【真实缺陷/YGO402】此处调用了Duel.Damage给予对方1000效果伤害且tg已设置CATEGORY_DAMAGE操作信息，但initial_effect中e1的SetCategory只写了CATEGORY_DRAW而漏写CATEGORY_DAMAGE，会导致依赖GetCategory()判定伤害效果的卡/AI无法识别；应改为e1:SetCategory(CATEGORY_DRAW+CATEGORY_DAMAGE)
	Duel.Damage(1-tp,1000,REASON_EFFECT)
	-- 因卡片效果让控制者从卡组抽1张卡
	Duel.Draw(tp,1,REASON_EFFECT)
end
