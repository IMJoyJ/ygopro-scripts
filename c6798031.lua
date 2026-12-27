--ライゼオル・クロス
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己若非同名卡不在自己场上存在的怪兽则不能超量召唤。
-- ②：以「雷火沸动交界机」以外的自己墓地2张「雷火沸动」卡为对象才能发动。那些卡用喜欢的顺序回到卡组下面。那之后，自己抽1张。
-- ③：1回合1次，对方发动的怪兽的效果的处理时，自己可以把自己场上的「雷火沸动」超量怪兽1个超量素材取除。那个场合，那个效果无效化。
local s,id,o=GetID()
-- 初始化「雷火沸动交界机」的卡片效果：注册场地魔法发动效果e0，以及超量召唤限制e1、墓地回收并抽卡的起动效果e2、取除素材无效对方怪兽效果的永续诱发处理效果e3
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：自己超量召唤的只能是同名卡不在自己场上存在的怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以「雷火沸动交界机」以外的自己墓地2张「雷火沸动」卡为对象才能发动。那些卡用喜欢的顺序回到卡组下面。那之后，自己抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收并抽卡"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- ③：1回合1次，对方发动的怪兽的效果的处理时，自己可以把自己场上的「雷火沸动」超量怪兽1个超量素材取除。那个场合，那个效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"无效"
	-- [信息提示/YGO402] e3 为不入连锁的 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS 效果；经核查 ocgcore（libcard.cpp:1882、libeffect.cpp），SetCategory 仅在入连锁效果的分类检测等处使用，此处设置 CATEGORY_DISABLE 属于冗余代码（无实际功能影响），建议移除。
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(s.discon)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选表侧表示且卡名与传入卡号 code 相同的卡
function s.spfilter(c,code)
	return c:IsFaceup() and c:IsCode(code)
end
-- 超量召唤限制判定函数：当尝试进行超量召唤且自己场上已存在表侧表示的同名卡时返回 true（禁止此次召唤）
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 若特殊召唤方式为超量召唤（SUMMON_TYPE_XYZ），且自己场上（LOCATION_ONFIELD）已存在表侧表示的与拟召唤怪兽同名的卡，则禁止该超量召唤
	return sumtype==SUMMON_TYPE_XYZ and Duel.IsExistingMatchingCard(s.spfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil,c:GetCode())
end
-- 过滤函数：筛选自己墓地中卡名不为「雷火沸动交界机」（id）、属于「雷火沸动」字段（0x1be）且可以返回卡组的卡
function s.tdfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1be) and c:IsAbleToDeck() and c:IsLocation(LOCATION_GRAVE)
end
-- ②效果的发动目标与对象检查：转对象时校验对象是否在自己墓地且满足 tdfilter；发动时检查自己是否能抽1张卡且墓地是否存在至少2张可回收对象
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查发动条件：自己玩家 tp 是否可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 检查发动条件：自己墓地是否存在至少2张满足 tdfilter 且可成为效果对象的卡
		and Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向自己玩家发送选择提示：「请选择要返回卡组的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地精确选择2张满足 tdfilter 的卡作为当前连锁的效果对象
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 登记操作信息：预计将选中的 g（2张）返回卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
	-- 登记操作信息：预计让玩家 tp 抽1张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：过滤仍与连锁相关且不受王家长眠之谷影响的墓地对象，将它们按喜欢的顺序放回卡组底，若有卡回到卡组/额外卡组则中断时点后抽1张卡
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取仍与本次连锁保持联系的对象卡，并通过 aux.NecroValleyFilter() 过滤掉受王家长眠之谷影响而无法移动的卡
	local tg=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(),nil)
	if #tg>0 then
		-- 让玩家 tp 按自己喜欢的顺序把筛选后的 tg 放回卡组（或额外卡组）最下面，并返回实际操作的数量 ct
		local ct=aux.PlaceCardsOnDeckBottom(tp,tg)
		if ct>0 and tg:IsExists(Card.IsLocation,1,nil,LOCATION_DECK+LOCATION_EXTRA) then
			-- 中断当前效果处理（BreakEffect），使后续抽卡视为与回卡组不同时处理（会影响错时点判定）
			Duel.BreakEffect()
			-- 让玩家 tp 以效果原因（REASON_EFFECT）抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end
-- 过滤函数：筛选场上表侧表示的「雷火沸动」超量怪兽，且该怪兽控制者能通过效果从其上取除至少1个超量素材
function s.disfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsSetCard(0x1be) and c:IsFaceup() and c:CheckRemoveOverlayCard(c:GetControler(),1,REASON_EFFECT)
end
-- ③效果的适用条件：对方发动的怪兽效果正在处理、该连锁可被无效、自己场上有可取除素材的「雷火沸动」超量怪兽，且本卡本回合尚未登记过使用标记（FlagEffect）
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断触发该连锁的是对方玩家（rp==1-tp）、该连锁效果可被无效化，且发动的效果类型属于怪兽效果
	return rp==1-tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER)
		-- 检查自己怪兽区（LOCATION_MZONE）是否存在至少1只满足 disfilter 的「雷火沸动」超量怪兽
		and Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_MZONE,0,1,nil)
		and e:GetHandler():GetFlagEffect(id)<=0
end
-- ③效果的处理函数：询问自己是否适用该效果；若同意则选择自己场上1只「雷火沸动」超量怪兽取除1个素材，显示卡片发动提示、无效对方该连锁效果，并登记本回合已使用标记
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 询问玩家 tp 是否选择适用「雷火沸动交界机」的③效果来无效对方的怪兽效果
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,3)) then  --"是否适用「雷火沸动交界机」的效果来无效？"
		-- 向自己玩家发送选择提示：「请选择要取除超量素材的怪兽」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)  --"请选择要取除超量素材的怪兽"
		-- 让玩家 tp 从自己怪兽区选择1只满足 disfilter 的「雷火沸动」超量怪兽并取其第一张卡 tc
		local tc=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
		-- [真实缺陷/LUA108] ocgcore（libcard.cpp:1601-1619）中 Card.RemoveOverlayCard 返回整数（实际取除的素材数），Lua 中 0 也视为真值！若实际取除失败返回 0（如处理中受特殊规则/状态变化导致未能取除），条件依然成立并会错误执行提示、无效对方效果及消耗本回合使用次数；应改为 tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT)>0（或 ~=0）。
		if tc and tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT) then
			-- 向双方提示发动卡片「雷火沸动交界机」（id）的效果动画/信息（HINT_CARD）
			Duel.Hint(HINT_CARD,0,id)
			-- 使连锁序号 ev 的对方怪兽效果无效化（Duel.NegateEffect）
			Duel.NegateEffect(ev)
			e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,4))  --"已使用过无效怪兽的效果"
		end
	end
end
